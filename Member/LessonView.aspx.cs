using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Member
{
    public partial class LessonView : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Member", this);
            if (Request.QueryString["courseId"] == null) Response.Redirect("Dashboard.aspx");
            
            if (!IsPostBack)
            {
                int cid = int.Parse(Request.QueryString["courseId"]);
                LoadList(cid);
                
                if (Request.QueryString["moduleId"] != null)
                {
                    LoadLesson(int.Parse(Request.QueryString["moduleId"]));
                }
            }
        }

        private void LoadList(int cid)
        {
            string sql = "SELECT * FROM Modules WHERE CourseId = @C ORDER BY OrderNo";
            rptList.DataSource = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@C", cid) });
            rptList.DataBind();
        }

        public string VideoUrl = "";
        
        private void LoadLesson(int mid)
        {
            string typeSql = "SELECT ModuleType, Title FROM Modules WHERE ModuleId = @M";
            DataTable dtType = DB.ExecuteQuery(typeSql, new SqlParameter[] { new SqlParameter("@M", mid) });
            if (dtType.Rows.Count == 0) return;

            string type = dtType.Rows[0]["ModuleType"].ToString();
            hTitle.InnerText = dtType.Rows[0]["Title"].ToString();

            if (type == "Quiz")
            {
                LoadQuiz(mid);
                return;
            }
            
            pnlQuiz.Visible = false;
            divContent.Visible = true;

            // Join Modules and ModuleLessons to get content
            string sql = "SELECT m.Title, ml.ContentText, ml.VideoUrl FROM Modules m LEFT JOIN ModuleLessons ml ON m.ModuleId = ml.ModuleId WHERE m.ModuleId = @M";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@M", mid) });
            if (dt.Rows.Count > 0)
            {
                hTitle.InnerText = dt.Rows[0]["Title"].ToString();
                
                string content = dt.Rows[0]["ContentText"] != DBNull.Value ? dt.Rows[0]["ContentText"].ToString() : "";
                divContent.InnerHtml = content; 
                
                VideoUrl = dt.Rows[0]["VideoUrl"] != DBNull.Value ? dt.Rows[0]["VideoUrl"].ToString() : "";
                divVideo.Visible = !string.IsNullOrEmpty(VideoUrl);
            }
            
            SetupNavigation(mid);
            MarkAsComplete(mid);
        }

        private void SetupNavigation(int currentModId)
        {
             // Get current order and course
             string sql = "SELECT CourseId, OrderNo FROM Modules WHERE ModuleId = @M";
             DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@M", currentModId) });
             if (dt.Rows.Count == 0) return;
             
             int cid = (int)dt.Rows[0]["CourseId"];
             int order = (int)dt.Rows[0]["OrderNo"];
             
             // Find Prev
             string sqlPrev = "SELECT TOP 1 ModuleId FROM Modules WHERE CourseId=@C AND OrderNo < @O ORDER BY OrderNo DESC";
             var prevId = DB.ExecuteScalar(sqlPrev, new SqlParameter[] { new SqlParameter("@C", cid), new SqlParameter("@O", order) });
             if (prevId != null) {
                 btnPrev.Visible = true;
                 btnPrev.CommandArgument = prevId.ToString() + "|" + cid;
             } else btnPrev.Visible = false;
             
             // Find Next
             string sqlNext = "SELECT TOP 1 ModuleId FROM Modules WHERE CourseId=@C AND OrderNo > @O ORDER BY OrderNo ASC";
             var nextId = DB.ExecuteScalar(sqlNext, new SqlParameter[] { new SqlParameter("@C", cid), new SqlParameter("@O", order) });
             if (nextId != null) {
                 btnNext.Visible = true;
                 btnNext.CommandArgument = nextId.ToString() + "|" + cid;
             } else btnNext.Visible = false;
        }

        private void MarkAsComplete(int mid)
        {
            try {
                int userId = (int)Session["UserId"];
                string sqlInsert = "IF NOT EXISTS (SELECT 1 FROM UserProgress WHERE UserId=@U AND ModuleId=@M) INSERT INTO UserProgress VALUES (@U, @M, GETDATE())";
                DB.ExecuteNonQuery(sqlInsert, new SqlParameter[] { new SqlParameter("@U", userId), new SqlParameter("@M", mid) });
            } catch {}
        }

        protected void btnPrev_Click(object sender, EventArgs e) {
            string[] args = ((Button)sender).CommandArgument.Split('|');
            Response.Redirect("LessonView.aspx?courseId=" + args[1] + "&moduleId=" + args[0]);
        }

        protected void btnNext_Click(object sender, EventArgs e) {
            string[] args = ((Button)sender).CommandArgument.Split('|');
            Response.Redirect("LessonView.aspx?courseId=" + args[1] + "&moduleId=" + args[0]);
        }

        private void LoadQuiz(int mid)
        {
            divVideo.Visible = false;
            divContent.Visible = false;
            pnlQuiz.Visible = true;
            
            SetupNavigation(mid);
            MarkAsComplete(mid); // Mark quiz as complete on view? Or wait for submit? User asked "auto know user already go through".
            
            string sql = @"SELECT q.* FROM QuizQuestions q 
                           JOIN ModuleQuizzes mq ON q.QuizId = mq.QuizId 
                           WHERE mq.ModuleId = @M";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@M", mid) });
            rptQuiz.DataSource = dt;
            rptQuiz.DataBind();
            
            RestoreQuizState();
        }

        private void RestoreQuizState()
        {
            int score = 0;
            int total = 0;
            int answeredCount = 0;
            int userId = (int)Session["UserId"];

            foreach (RepeaterItem item in rptQuiz.Items)
            {
                RadioButtonList rbl = (RadioButtonList)item.FindControl("rblOptions");
                HiddenField hf = (HiddenField)item.FindControl("hfCorrect");
                HiddenField hfQId = (HiddenField)item.FindControl("hfQuestionId");
                Label lbl = (Label)item.FindControl("lblFeedback");

                if (hfQId != null && !string.IsNullOrEmpty(hfQId.Value))
                {
                    string sqlCheck = "SELECT TOP 1 SelectedAnswer, IsCorrect FROM UserQuizAnswers WHERE UserId=@U AND QuestionId=@Q ORDER BY AnsweredDate DESC";
                    DataTable dtAns = DB.ExecuteQuery(sqlCheck, new SqlParameter[] { 
                        new SqlParameter("@U", userId),
                        new SqlParameter("@Q", hfQId.Value)
                    });

                    if (dtAns.Rows.Count > 0)
                    {
                        string selected = dtAns.Rows[0]["SelectedAnswer"].ToString();
                        
                        try {
                            if (rbl.Items.FindByValue(selected) != null)
                                rbl.SelectedValue = selected;
                        } catch {}

                        string correctAnswer = hf.Value;
                        string correctText = "Answer " + correctAnswer;
                        ListItem correctItem = rbl.Items.FindByValue(correctAnswer);
                        if (correctItem != null) correctText = correctItem.Text;

                        if (selected == correctAnswer) // Or check IsCorrect col
                        {
                            score++;
                            lbl.Text = "Correct!";
                            lbl.ForeColor = System.Drawing.Color.FromArgb(46, 204, 113);
                            lbl.BackColor = System.Drawing.Color.FromArgb(235, 250, 235);
                            lbl.BorderStyle = BorderStyle.Solid;
                            lbl.BorderWidth = Unit.Pixel(1);
                            lbl.BorderColor = System.Drawing.Color.FromArgb(46, 204, 113);
                        }
                        else
                        {
                            lbl.Text = "Incorrect. The correct answer is: <strong>" + correctText + "</strong>";
                            lbl.ForeColor = System.Drawing.Color.FromArgb(231, 76, 60);
                            lbl.BackColor = System.Drawing.Color.FromArgb(253, 237, 236);
                            lbl.BorderStyle = BorderStyle.Solid;
                            lbl.BorderWidth = Unit.Pixel(1);
                            lbl.BorderColor = System.Drawing.Color.FromArgb(231, 76, 60);
                        }
                        lbl.Visible = true;
                        answeredCount++;
                    }
                }
                total++;
            }

            if (answeredCount > 0)
            {
                 lblQuizResult.Text = "You scored " + score + " out of " + total;
                 lblQuizResult.ForeColor = score == total ? System.Drawing.Color.Green : System.Drawing.Color.Orange;
                 // If all answered, maybe disable submit?
                 if (answeredCount == total) btnSubmitQuiz.Enabled = false;
            }
        }

        protected void rptQuiz_ItemDataBound(object sender, System.Web.UI.WebControls.RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == System.Web.UI.WebControls.ListItemType.Item || e.Item.ItemType == System.Web.UI.WebControls.ListItemType.AlternatingItem)
            {
                DataRowView drv = (DataRowView)e.Item.DataItem;
                RadioButtonList rbl = (RadioButtonList)e.Item.FindControl("rblOptions");
                
                if (drv["OptionA"] != DBNull.Value) rbl.Items.Add(new ListItem(drv["OptionA"].ToString(), "A"));
                if (drv["OptionB"] != DBNull.Value) rbl.Items.Add(new ListItem(drv["OptionB"].ToString(), "B"));
                if (drv["OptionC"] != DBNull.Value) rbl.Items.Add(new ListItem(drv["OptionC"].ToString(), "C"));
                if (drv["OptionD"] != DBNull.Value) rbl.Items.Add(new ListItem(drv["OptionD"].ToString(), "D"));
            }
        }

        protected void btnSubmitQuiz_Click(object sender, EventArgs e)
        {
            int score = 0;
            int total = 0;
            foreach (RepeaterItem item in rptQuiz.Items)
            {
                RadioButtonList rbl = (RadioButtonList)item.FindControl("rblOptions");
                HiddenField hf = (HiddenField)item.FindControl("hfCorrect");
                Label lbl = (Label)item.FindControl("lblFeedback");
                
                string correctAnswer = hf.Value;
                string correctText = "Answer " + correctAnswer;
                
                // Try to find the text of the correct answer
                ListItem correctItem = rbl.Items.FindByValue(correctAnswer);
                if (correctItem != null) correctText = correctItem.Text;

                // Normalize for comparison
                string cleanSelected = rbl.SelectedValue.Trim();
                string cleanCorrect = hf.Value.Trim();

                if (string.Equals(cleanSelected, cleanCorrect, StringComparison.OrdinalIgnoreCase))
                {
                    score++;
                    lbl.Text = "Correct!";
                    lbl.ForeColor = System.Drawing.Color.FromArgb(46, 204, 113); // Green
                    lbl.BackColor = System.Drawing.Color.FromArgb(235, 250, 235);
                    lbl.BorderStyle = BorderStyle.Solid;
                    lbl.BorderWidth = Unit.Pixel(1);
                    lbl.BorderColor = System.Drawing.Color.FromArgb(46, 204, 113);
                }
                else
                {
                    lbl.Text = "Incorrect. The correct answer is: <strong>" + correctText + "</strong>";
                    lbl.ForeColor = System.Drawing.Color.FromArgb(231, 76, 60); // Red
                    lbl.BackColor = System.Drawing.Color.FromArgb(253, 237, 236);
                    lbl.BorderStyle = BorderStyle.Solid;
                    lbl.BorderWidth = Unit.Pixel(1);
                    lbl.BorderColor = System.Drawing.Color.FromArgb(231, 76, 60);
                }
                lbl.Visible = true;
                total++;

                // Save Answer to DB
                try {
                     int userId = (int)Session["UserId"];
                     
                     HiddenField hfQId = (HiddenField)item.FindControl("hfQuestionId");
                     int qId = 0;
                     if (hfQId != null && int.TryParse(hfQId.Value, out qId)) {
                         string sqlInsert = @"INSERT INTO UserQuizAnswers (UserId, QuestionId, SelectedAnswer, IsCorrect, AnsweredDate) 
                                              VALUES (@U, @Q, @A, @C, GETDATE())";
                         
                         DB.ExecuteNonQuery(sqlInsert, new SqlParameter[] {
                             new SqlParameter("@U", userId),
                             new SqlParameter("@Q", qId),
                             new SqlParameter("@A", rbl.SelectedValue),
                             new SqlParameter("@C", (rbl.SelectedValue == hf.Value))
                         });
                     }
                } catch { /* Fail silently to not block user */ }
            }
            lblQuizResult.Text = "You scored " + score + " out of " + total;
            lblQuizResult.ForeColor = score == total ? System.Drawing.Color.Green : System.Drawing.Color.Orange;
            btnSubmitQuiz.Enabled = false;
        }
    }
}
