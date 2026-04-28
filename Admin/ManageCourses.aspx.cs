using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Admin
{
    public partial class ManageCourses : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Admin", this);
            if (!IsPostBack)
            {
                BindGrid();
            }
        }

        private void BindGrid()
        {
            gvCourses.DataSource = DB.ExecuteQuery("SELECT * FROM Courses");
            gvCourses.DataBind();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            // Default thumbnail path
            string thumbnailPath = "/Images/default-course.png";

            // Check if user uploaded a file
            if (fuThumbnail.HasFile)
            {
                try
                {
                    // Get file extension
                    string fileExt = Path.GetExtension(fuThumbnail.FileName).ToLower();
                    
                    // Validate file type
                    string[] allowedExtensions = { ".jpg", ".jpeg", ".png", ".gif" };
                    bool isValidType = false;
                    foreach (string ext in allowedExtensions)
                    {
                        if (fileExt == ext)
                        {
                            isValidType = true;
                            break;
                        }
                    }

                    if (!isValidType)
                    {
                        Response.Write("<script>alert('Invalid file type. Please upload JPG, PNG, or GIF.');</script>");
                        return;
                    }

                    // Validate file size (max 5MB)
                    if (fuThumbnail.PostedFile.ContentLength > 5242880)
                    {
                        Response.Write("<script>alert('File size exceeds 5MB limit.');</script>");
                        return;
                    }

                    // Generate unique filename to prevent overwrites
                    string uniqueFileName = DateTime.Now.ToString("yyyyMMddHHmmss") + "_" + fuThumbnail.FileName;
                    
                    // Get physical path to Images folder
                    string uploadFolder = Server.MapPath("~/Images/");
                    string filePath = uploadFolder + uniqueFileName;

                    // Save file to server
                    fuThumbnail.SaveAs(filePath);

                    // Store relative path for database
                    thumbnailPath = "/Images/" + uniqueFileName;
                }
                catch (Exception ex)
                {
                    Response.Write("<script>alert('Error uploading file: " + ex.Message + "');</script>");
                    return;
                }
            }

            // Insert course into database
            string sql = "INSERT INTO Courses (Title, Description, Level, ThumbnailPath) VALUES (@T, @D, @L, @P)";
            SqlParameter[] p = {
                new SqlParameter("@T", txtTitle.Text),
                new SqlParameter("@D", txtDesc.Text),
                new SqlParameter("@L", ddlLevel.SelectedValue),
                new SqlParameter("@P", thumbnailPath)
            };
            DB.ExecuteNonQuery(sql, p);
            
            // Refresh grid and clear form
            BindGrid();
            txtTitle.Text = ""; 
            txtDesc.Text = "";
        }

        protected void gvCourses_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = (int)gvCourses.DataKeys[e.RowIndex].Value;
            DB.ExecuteNonQuery("DELETE FROM Courses WHERE CourseId=@Id", new SqlParameter[] { new SqlParameter("@Id", id) });
            BindGrid();
        }

        protected void gvCourses_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvCourses.EditIndex = e.NewEditIndex;
            BindGrid();
        }

        protected void gvCourses_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvCourses.EditIndex = -1;
            BindGrid();
        }

        protected void gvCourses_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int id = (int)gvCourses.DataKeys[e.RowIndex].Value;
            string title = ((TextBox)gvCourses.Rows[e.RowIndex].Cells[1].Controls[0]).Text;
            string level = ((TextBox)gvCourses.Rows[e.RowIndex].Cells[2].Controls[0]).Text;

            string sql = "UPDATE Courses SET Title=@T, Level=@L WHERE CourseId=@Id";
            SqlParameter[] p = {
                new SqlParameter("@T", title),
                new SqlParameter("@L", level),
                new SqlParameter("@Id", id)
            };
            DB.ExecuteNonQuery(sql, p);
            gvCourses.EditIndex = -1;
            BindGrid();
        }
    }
}
