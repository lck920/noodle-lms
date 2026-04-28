using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Admin
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Admin", this);
            
            if (!IsPostBack)
            {
                LoadStats();
                BindPending();
            }
        }

        private void LoadStats()
        {
            lblUsers.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role='Member'").ToString();
            lblLecturers.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role='Lecturer'").ToString();
            lblCourses.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM Courses").ToString();
            lblPending.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM Courses WHERE Status='PendingReview'").ToString();
        }

        private void BindPending()
        {
            string sql = @"
                SELECT c.*, u.FullName as LecturerName 
                FROM Courses c 
                JOIN Users u ON c.CreatedBy = u.UserId 
                WHERE c.Status = 'PendingReview' 
                ORDER BY c.CreatedDate ASC";
            
            gvPending.DataSource = DB.ExecuteQuery(sql);
            gvPending.DataBind();
        }

        protected void gvPending_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Approve")
            {
                string id = e.CommandArgument.ToString();
                DB.ExecuteNonQuery("UPDATE Courses SET Status='Accepted' WHERE CourseId=@Id", 
                    new System.Data.SqlClient.SqlParameter[] { new System.Data.SqlClient.SqlParameter("@Id", id) });
                
                ShowMessage("Course Accepted and Published!", true);
                BindPending();
                LoadStats();
            }
            else if (e.CommandName == "Reject")
            {
                string id = e.CommandArgument.ToString();
                DB.ExecuteNonQuery("UPDATE Courses SET Status='Rejected' WHERE CourseId=@Id", 
                    new System.Data.SqlClient.SqlParameter[] { new System.Data.SqlClient.SqlParameter("@Id", id) });
                
                ShowMessage("Course Rejected.", false);
                BindPending();
                LoadStats();
            }
        }

        private void ShowMessage(string msg, bool success)
        {
            lblMsg.Text = msg;
            lblMsg.Visible = true;
            lblMsg.ForeColor = success ? System.Drawing.Color.Green : System.Drawing.Color.Red;
            lblMsg.CssClass = success ? "alert alert-success d-block" : "alert alert-danger d-block";
        }
    }
}
