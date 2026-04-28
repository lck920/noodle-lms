using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using System.Web.UI;
using NoodleLearningSystem.Include;
using System.Web.Services;
using System.Collections.Generic;

namespace NoodleLearningSystem.Lecturer
{
    public partial class ManageContent : System.Web.UI.Page
    {
        protected int CourseId = 0;
        protected string CourseStatus = "";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"].ToString() != "Lecturer")
            {
                Response.Redirect("~/Auth/Login.aspx");
            }

            if (Request.QueryString["CourseId"] != null)
            {
                CourseId = Convert.ToInt32(Request.QueryString["CourseId"]);
            }
            else
            {
                Response.Redirect("ManageCourses.aspx");
            }

            if (!IsPostBack)
            {
                LoadCourseTitle();
                LoadModules();
            }
        }

        private void LoadCourseTitle()
        {
            string sql = "SELECT Title, Status FROM Courses WHERE CourseId = @Id";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Id", CourseId) });
            if (dt.Rows.Count > 0)
            {
                string title = dt.Rows[0]["Title"].ToString();
                CourseStatus = dt.Rows[0]["Status"].ToString();
                pageTitle.InnerText = "Manage Content: " + title;
            }
        }

        private void LoadModules()
        {
            string sql = "SELECT * FROM Modules WHERE CourseId = @Id ORDER BY OrderNo ASC";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Id", CourseId) });
            rptModules.DataSource = dt;
            rptModules.DataBind();
        }

        protected void btnAddModule_Click(object sender, EventArgs e)
        {
            string title = txtNewTitle.Text.Trim();
            string type = hfSelectedType.Value; 
            
            if (string.IsNullOrEmpty(type))
            {
                return; 
            }
            
            string sqlOrder = "SELECT ISNULL(MAX(OrderNo), 0) + 1 FROM Modules WHERE CourseId = @C";
            int nextOrder = (int)DB.ExecuteScalar(sqlOrder, new SqlParameter[] { new SqlParameter("@C", CourseId) });

            string sql = "INSERT INTO Modules (CourseId, Title, ModuleType, OrderNo) VALUES (@C, @T, @Type, @O); SELECT SCOPE_IDENTITY();";
            int modId = Convert.ToInt32(DB.ExecuteScalar(sql, new SqlParameter[] {
                new SqlParameter("@C", CourseId),
                new SqlParameter("@T", title),
                new SqlParameter("@Type", type),
                new SqlParameter("@O", nextOrder)
            }));

            if (type == "Lesson")
            {
                DB.ExecuteNonQuery("INSERT INTO ModuleLessons (ModuleId, VideoUrl, ContentText) VALUES (@M, '', '')", 
                    new SqlParameter[] { new SqlParameter("@M", modId) });
            }
            else if (type == "Quiz")
            {
                DB.ExecuteNonQuery("INSERT INTO ModuleQuizzes (ModuleId) VALUES (@M)", 
                    new SqlParameter[] { new SqlParameter("@M", modId) });
            }

            txtNewTitle.Text = "";
            hfSelectedType.Value = "";
            Response.Redirect(Request.RawUrl);
        }

        protected void rptModules_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                DataRowView drv = (DataRowView)e.Item.DataItem;
                string type = drv["ModuleType"].ToString();
                int modId = Convert.ToInt32(drv["ModuleId"]);

                Panel pnlLesson = (Panel)e.Item.FindControl("pnlLesson");
                Panel pnlQuiz = (Panel)e.Item.FindControl("pnlQuiz");

                if (type == "Lesson")
                {
                    pnlLesson.Visible = true;
                    string sql = "SELECT * FROM ModuleLessons WHERE ModuleId = @M";
                    DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@M", modId) });
                    if (dt.Rows.Count > 0)
                    {
                        ((TextBox)e.Item.FindControl("txtVideo")).Text = dt.Rows[0]["VideoUrl"].ToString();
                        ((TextBox)e.Item.FindControl("txtContent")).Text = dt.Rows[0]["ContentText"].ToString();
                    }
                }
                else if (type == "Quiz")
                {
                    pnlQuiz.Visible = true;
                    Repeater rptQ = (Repeater)e.Item.FindControl("rptQuestions");
                    string sqlQ = "SELECT q.* FROM QuizQuestions q JOIN ModuleQuizzes mq ON q.QuizId = mq.QuizId WHERE mq.ModuleId = @M";
                    rptQ.DataSource = DB.ExecuteQuery(sqlQ, new SqlParameter[] { new SqlParameter("@M", modId) });
                    rptQ.DataBind();
                }
            }
        }

        protected void rptModules_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int modId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Remove")
            {
                DB.ExecuteNonQuery("DELETE FROM Modules WHERE ModuleId = @M", new SqlParameter[] { new SqlParameter("@M", modId) });
                LoadModules();
            }
            else if (e.CommandName == "MoveUp")
            {
                // TODO: Swap logic
            }
            else if (e.CommandName == "SaveLesson")
            {
                TextBox vid = (TextBox)e.Item.FindControl("txtVideo");
                TextBox txt = (TextBox)e.Item.FindControl("txtContent");
                
                string sql = "UPDATE ModuleLessons SET VideoUrl=@V, ContentText=@T WHERE ModuleId=@M";
                DB.ExecuteNonQuery(sql, new SqlParameter[] {
                    new SqlParameter("@V", vid.Text.Trim()),
                    new SqlParameter("@T", txt.Text),
                    new SqlParameter("@M", modId)
                });
                LoadModules();
            }
            else if (e.CommandName == "AddQuestion")
            {
                string sqlQuizId = "SELECT QuizId FROM ModuleQuizzes WHERE ModuleId=@M";
                int quizId = (int)DB.ExecuteScalar(sqlQuizId, new SqlParameter[] { new SqlParameter("@M", modId) });

                TextBox qText = (TextBox)e.Item.FindControl("txtQText");
                DropDownList dtype = (DropDownList)e.Item.FindControl("ddlQType");
                TextBox ans = (TextBox)e.Item.FindControl("txtAns");
                TextBox optA = (TextBox)e.Item.FindControl("txtOptA");
                TextBox optB = (TextBox)e.Item.FindControl("txtOptB");
                TextBox optC = (TextBox)e.Item.FindControl("txtOptC");
                TextBox optD = (TextBox)e.Item.FindControl("txtOptD");

                string sql = @"INSERT INTO QuizQuestions (QuizId, QuestionText, QuestionType, OptionA, OptionB, OptionC, OptionD, CorrectAnswer)
                       VALUES (@Q, @Text, @Type, @A, @B, @C, @D, @Ans)";
                
                DB.ExecuteNonQuery(sql, new SqlParameter[] {
                    new SqlParameter("@Q", quizId),
                    new SqlParameter("@Text", qText.Text),
                    new SqlParameter("@Type", dtype.SelectedValue),
                    new SqlParameter("@A", optA.Text),
                    new SqlParameter("@B", optB.Text),
                    new SqlParameter("@C", optC.Text),
                    new SqlParameter("@D", optD.Text),
                    new SqlParameter("@Ans", ans.Text)
                });

                LoadModules(); // Refresh page to see new question
            }
        }
        
        protected void rptQuestions_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
             if (e.CommandName == "DeleteQuestion")
             {
                 int qId = Convert.ToInt32(e.CommandArgument);
                 DB.ExecuteNonQuery("DELETE FROM QuizQuestions WHERE QuestionId = @Id", new SqlParameter[] { new SqlParameter("@Id", qId) });
                 LoadModules();
             }
        }

        [WebMethod]
        public static string UpdateModuleOrder(List<ModuleOrderData> items)
        {
            try
            {
                foreach (var item in items)
                {
                    DB.ExecuteNonQuery("UPDATE Modules SET OrderNo = @O WHERE ModuleId = @M", new SqlParameter[] {
                         new SqlParameter("@O", item.order),
                         new SqlParameter("@M", item.id)
                     });
                }
                return "Success";
            }
            catch (Exception ex) { return "Error: " + ex.Message; }
        }
    }

    public class ModuleOrderData
    {
        public int id { get; set; }
        public int order { get; set; }
    }
}
