using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Lecturer
{
    public partial class ManageLessons : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Lecturer", this);
            if (!IsPostBack)
            {
                LoadCourses();
                BindGrid();
            }
        }

        private void LoadCourses()
        {
            ddlCourse.DataSource = DB.ExecuteQuery("SELECT CourseId, Title FROM Courses");
            ddlCourse.DataTextField = "Title";
            ddlCourse.DataValueField = "CourseId";
            ddlCourse.DataBind();
        }

        private void BindGrid()
        {
            string sql = "SELECT L.*, C.Title as CourseTitle FROM Lessons L JOIN Courses C ON L.CourseId = C.CourseId ORDER BY C.Title, L.OrderNo";
            gvLessons.DataSource = DB.ExecuteQuery(sql);
            gvLessons.DataBind();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string sql = "INSERT INTO Lessons (CourseId, Title, VideoUrl, ContentText, OrderNo) VALUES (@C, @T, @V, @Con, @O)";
            SqlParameter[] p = {
                new SqlParameter("@C", ddlCourse.SelectedValue),
                new SqlParameter("@T", txtTitle.Text),
                new SqlParameter("@V", txtVid.Text),
                new SqlParameter("@Con", txtContent.Text),
                new SqlParameter("@O", txtOrder.Text)
            };
            DB.ExecuteNonQuery(sql, p);
            BindGrid();
            txtTitle.Text = "";
        }

        protected void gvLessons_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = (int)gvLessons.DataKeys[e.RowIndex].Value;
            DB.ExecuteNonQuery("DELETE FROM Lessons WHERE LessonId=@Id", new SqlParameter[] { new SqlParameter("@Id", id) });
            BindGrid();
        }
    }
}
