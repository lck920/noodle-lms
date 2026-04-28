using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class CourseDetails : System.Web.UI.Page
    {
        protected global::System.Web.UI.WebControls.Repeater rptLessons;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.QueryString["id"] == null) Response.Redirect("Courses.aspx");

            if (!IsPostBack)
            {
                LoadCourse();
            }
        }

        private void LoadCourse()
        {
            string id = Request.QueryString["id"];
            string sql = "SELECT * FROM Courses WHERE CourseId = @Id";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Id", id) });

            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                string status = r["Status"].ToString();
                
                // STRICT RULE: Only Accepted or Closed courses can be viewed
                if (status != "Accepted" && status != "Closed")
                {
                    Response.Redirect("Courses.aspx");
                    return;
                }

                hTitle.InnerText = r["Title"].ToString();
                spDesc.InnerText = r["Description"].ToString();
                spLevel.InnerText = r["Level"].ToString();
                
                if (status == "Closed") IsClosed = true;
            }

            string sqlLessons = "SELECT * FROM Modules WHERE CourseId = @Id ORDER BY OrderNo";
            rptLessons.DataSource = DB.ExecuteQuery(sqlLessons, new SqlParameter[] { new SqlParameter("@Id", id) });
            rptLessons.DataBind();
            
            // Allow enroll check?
             if (Session["UserId"] != null)
             {
                 string role = Session["Role"] as string;

                     if (role == "Lecturer")
                 {
                     // Check ownership
                     string ownerSql = "SELECT CreatedBy FROM Courses WHERE CourseId = @C";
                     int ownerId = (int)DB.ExecuteScalar(ownerSql, new SqlParameter[] { new SqlParameter("@C", id) });
                     
                     if (ownerId == Convert.ToInt32(Session["UserId"]))
                     {
                         // Owner: Show Manage Content
                         btnManageContent.Visible = true;
                         btnEnroll.Text = "Preview as Student"; // Or just hide it?
                     }
                     
                     btnEnroll.CssClass = "btn btn-outline-info";
                     btnEnroll.Enabled = false; // Preview mode not fully implemented yet
                 }
                 else
                 {
                     string check = "SELECT COUNT(*) FROM Enrollments WHERE UserId=@U AND CourseId=@C";
                     int count = (int)DB.ExecuteScalar(check, new SqlParameter[] {
                         new SqlParameter("@U", Session["UserId"]),
                         new SqlParameter("@C", id)
                     });
                     if (count > 0)
                     {
                         IsEnrolled = true;
                         btnEnroll.Text = "Go to Course";
                         btnEnroll.CssClass = "btn";
                     }
                     else if (IsClosed)
                     {
                         // Not enrolled and course is closed -> block enrollment
                         btnEnroll.Text = "Course Closed";
                         btnEnroll.CssClass = "btn btn-outline";
                         btnEnroll.Enabled = false;
                     }
                 }
             }
        }
        
        public bool IsEnrolled = false;
        public bool IsClosed = false;

        protected void btnEnroll_Click(object sender, EventArgs e)
        {
            string cid = Request.QueryString["id"];
            string uid = Session["UserId"].ToString();

             string check = "SELECT COUNT(*) FROM Enrollments WHERE UserId=@U AND CourseId=@C";
             int count = (int)DB.ExecuteScalar(check, new SqlParameter[] {
                 new SqlParameter("@U", uid),
                 new SqlParameter("@C", cid)
             });

             if (count == 0)
             {
                 string sql = "INSERT INTO Enrollments (UserId, CourseId) VALUES (@U, @C)";
                 DB.ExecuteNonQuery(sql, new SqlParameter[] {
                     new SqlParameter("@U", uid),
                     new SqlParameter("@C", cid)
                 });
             }
             
             Response.Redirect("~/Member/Dashboard.aspx");
        }
        public void btnManageContent_Click(object sender, EventArgs e)
        {
             // Redirect to builder
             string id = Request.QueryString["id"];
             Response.Redirect("Lecturer/ManageContent.aspx?CourseId=" + id);
        }
    }
}
