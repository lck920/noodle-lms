using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Lecturer
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is Lecturer
            AuthGuard.Check("Lecturer", this);
            
            if (!IsPostBack)
            {
                LoadMyCourses();
            }
        }

        private void LoadMyCourses()
        {
            int userId = (int)Session["UserId"];
            
            // Get courses created by this lecturer with enrollment count
            string sql = @"
                SELECT 
                    c.CourseId, 
                    c.Title, 
                    c.Level,
                    COUNT(e.EnrollmentId) as EnrollmentCount
                FROM Courses c
                LEFT JOIN Enrollments e ON c.CourseId = e.CourseId
                WHERE c.CreatedBy = @UserId
                GROUP BY c.CourseId, c.Title, c.Level
                ORDER BY c.CourseId DESC";
            
            SqlParameter[] parameters = { new SqlParameter("@UserId", userId) };
            DataTable dt = DB.ExecuteQuery(sql, parameters);
            
            gvMyCourses.DataSource = dt;
            gvMyCourses.DataBind();
        }
    }
}
