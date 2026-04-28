using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Member
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Member", this);
            if (!IsPostBack)
            {
                string sql = @"SELECT C.CourseId, C.Title, C.ThumbnailPath, C.Description,
                               (SELECT COUNT(*) FROM Modules WHERE CourseId = C.CourseId) AS TotalModules,
                               (SELECT COUNT(*) FROM UserProgress UP JOIN Modules M ON UP.ModuleId = M.ModuleId 
                                WHERE M.CourseId = C.CourseId AND UP.UserId = @Uid) AS CompletedModules
                               FROM Enrollments E 
                               JOIN Courses C ON E.CourseId = C.CourseId 
                               WHERE E.UserId = @Uid";
                DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Uid", Session["UserId"]) });
                
                if (dt.Rows.Count == 0) lblNone.Visible = true;
                
                
                rptMyCourses.DataSource = dt;
                rptMyCourses.DataBind();
            }
        }

        protected string GetProgress(object completed, object total)
        {
            if (completed == DBNull.Value || total == DBNull.Value) return "0";
            int c = Convert.ToInt32(completed);
            int t = Convert.ToInt32(total);
            if (t == 0) return "0";
            return (c * 100 / t).ToString();
        }
    }
}
