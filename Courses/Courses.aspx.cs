using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class Courses : System.Web.UI.Page
    {
        protected global::System.Web.UI.WebControls.TextBox txtSearch;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCourses("");
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadCourses(txtSearch.Text.Trim());
        }

        private void LoadCourses(string search)
        {
            string sql = @"SELECT c.*, 
                           (SELECT COUNT(*) FROM Enrollments e WHERE e.CourseId = c.CourseId) as StudentCount 
                           FROM Courses c 
                           WHERE c.Status IN ('Accepted', 'Closed')";

            if (!string.IsNullOrEmpty(search))
            {
                sql += " AND c.Title LIKE @S";
                DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@S", "%" + search + "%") });
                rptCourses.DataSource = dt;
            }
            else
            {
                DataTable dt = DB.ExecuteQuery(sql);
                rptCourses.DataSource = dt;
            }
            
            rptCourses.DataBind();
        }
    }
}
