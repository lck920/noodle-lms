using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Lecturer
{
    public partial class ManageCourses : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Lecturer", this);
            if (!IsPostBack)
            {
                BindGrid();
            }
        }

        private void BindGrid()
        {
            int userId = (int)Session["UserId"];
            // Updated query to fetch counts and status
            string sql = @"
                SELECT c.*, 
                    (SELECT COUNT(*) FROM Enrollments e WHERE e.CourseId = c.CourseId) as EnrollmentCount,
                    (SELECT COUNT(*) FROM CompletedCourses cc WHERE cc.CourseId = c.CourseId) as CompletionCount
                FROM Courses c 
                WHERE c.CreatedBy = @UserId
                ORDER BY c.CreatedDate DESC";
                
            SqlParameter[] p = { new SqlParameter("@UserId", userId) };
            gvCourses.DataSource = DB.ExecuteQuery(sql, p);
            gvCourses.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string title = txtTitle.Text.Trim();
            string desc = txtDesc.Text.Trim();
            string level = ddlLevel.SelectedValue;
            int userId = (int)Session["UserId"];

            // Image Upload Handling
            string thumbnailPath = null;
            if (fuThumbnail.HasFile)
            {
                try
                {
                    string fileExt = Path.GetExtension(fuThumbnail.FileName).ToLower();
                    string[] allowedExtensions = { ".jpg", ".jpeg", ".png", ".gif" };
                    bool isValidType = false;
                    foreach (string ext in allowedExtensions) if (fileExt == ext) isValidType = true;

                    if (!isValidType)
                    {
                        ShowMessage("Invalid file type. Please upload JPG, PNG, or GIF.", false);
                        return;
                    }

                    if (fuThumbnail.PostedFile.ContentLength > 5242880)
                    {
                        ShowMessage("File size exceeds 5MB limit.", false);
                        return;
                    }

                    string uniqueFileName = DateTime.Now.ToString("yyyyMMddHHmmss") + "_" + fuThumbnail.FileName;
                    string uploadFolder = Server.MapPath("~/Images/");
                    
                    // Create directory if not exists
                    if (!Directory.Exists(uploadFolder)) Directory.CreateDirectory(uploadFolder);

                    string filePath = uploadFolder + uniqueFileName;
                    fuThumbnail.SaveAs(filePath);
                    thumbnailPath = "/Images/" + uniqueFileName;
                }
                catch (Exception ex)
                {
                    ShowMessage("Error uploading file: " + ex.Message, false);
                    return;
                }
            }

            // INSERT or UPDATE Logic
            if (string.IsNullOrEmpty(hfCourseId.Value))
            {
                // New Course (Status Draft by default)
                string path = thumbnailPath ?? "/Images/default-course.png";
                
                string sql = @"INSERT INTO Courses (Title, Description, Level, ThumbnailPath, CreatedBy, Status, CreatedDate) 
                              VALUES (@T, @D, @L, @P, @U, 'Draft', GETDATE())";
                
                SqlParameter[] p = {
                    new SqlParameter("@T", title),
                    new SqlParameter("@D", desc),
                    new SqlParameter("@L", level),
                    new SqlParameter("@P", path),
                    new SqlParameter("@U", userId)
                };
                DB.ExecuteNonQuery(sql, p);

                // Update the grid immediately so the new course appears below
                ClearForm();
                BindGrid();
                ShowMessage("Course created successfully as Draft!", true);

                // Replace browser history state with a GET so refresh won't resubmit
                ScriptManager.RegisterStartupScript(this, GetType(), "prg",
                    "history.replaceState(null, document.title, location.pathname);", true);
            }
            else
            {
                // Update Existing Course
                int courseId = int.Parse(hfCourseId.Value);

                // Security check: Must belong to user and be in Draft status (double check)
                if (!IsDraftAndOwner(courseId, userId))
                {
                    ShowMessage("Cannot edit: Course is not in Draft status or not owned by you.", false);
                    ClearForm();
                    return;
                }

                string sql = "";
                SqlParameter[] p;

                // Logic to update image or remove it
                if (thumbnailPath != null)
                {
                    // New image uploaded
                    sql = "UPDATE Courses SET Title=@T, Description=@D, Level=@L, ThumbnailPath=@P WHERE CourseId=@Id AND CreatedBy=@U";
                    p = new SqlParameter[] {
                        new SqlParameter("@T", title), new SqlParameter("@D", desc), new SqlParameter("@L", level),
                        new SqlParameter("@P", thumbnailPath), new SqlParameter("@Id", courseId), new SqlParameter("@U", userId)
                    };
                }
                else if (chkRemoveImage.Checked)
                {
                    // Remove image (set to default)
                    sql = "UPDATE Courses SET Title=@T, Description=@D, Level=@L, ThumbnailPath='/Images/default-course.png' WHERE CourseId=@Id AND CreatedBy=@U";
                    p = new SqlParameter[] {
                        new SqlParameter("@T", title), new SqlParameter("@D", desc), new SqlParameter("@L", level),
                        new SqlParameter("@Id", courseId), new SqlParameter("@U", userId)
                    };
                }
                else
                {
                    // Keep existing image
                    sql = "UPDATE Courses SET Title=@T, Description=@D, Level=@L WHERE CourseId=@Id AND CreatedBy=@U";
                    p = new SqlParameter[] {
                        new SqlParameter("@T", title), new SqlParameter("@D", desc), new SqlParameter("@L", level),
                        new SqlParameter("@Id", courseId), new SqlParameter("@U", userId)
                    };
                }

                DB.ExecuteNonQuery(sql, p);
                ClearForm();
                BindGrid();
                ShowMessage("Course updated successfully!", true);

                // Clear the POST so refresh doesn't resubmit
                ScriptManager.RegisterStartupScript(this, GetType(), "prg",
                    "history.replaceState(null, document.title, location.pathname);", true);
            }
        }

        protected void gvCourses_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewDetails")
            {
                // Redirect to course details page (Note: CourseDetails expects 'id' parameter)
                Response.Redirect("~/Courses/CourseDetails.aspx?id=" + e.CommandArgument);
            }
            else if (e.CommandName == "EditCourse")
            {
                int courseId = Convert.ToInt32(e.CommandArgument);
                LoadCourseForEdit(courseId);
            }
            else if (e.CommandName == "View")
            {
                Response.Redirect("ManageContent.aspx?CourseId=" + e.CommandArgument);
            }
            else if (e.CommandName == "SubmitReview")
            {
                int courseId = Convert.ToInt32(e.CommandArgument);
                int userId = (int)Session["UserId"];

                if (IsDraftAndOwner(courseId, userId))
                {
                    string sql = "UPDATE Courses SET Status = 'PendingReview' WHERE CourseId = @Id";
                    DB.ExecuteNonQuery(sql, new SqlParameter[] { new SqlParameter("@Id", courseId) });
                    ShowMessage("Course submitted for review! It is now locked.", true);
                    BindGrid();
                    ClearForm(); // If it was being edited, clear it
                }
                else
                {
                    ShowMessage("Course cannot be submitted (Must be Draft and owned by you).", false);
                }
            }
            else if (e.CommandName == "Delete")
            {
                int courseId = Convert.ToInt32(e.CommandArgument);
                int userId = (int)Session["UserId"];
                
                // Only delete if Draft
                if (IsDraftAndOwner(courseId, userId))
                {
                    // 1. Delete Dependencies first (Enrollments, CompletedCourses, Lessons)
                    DB.ExecuteNonQuery("DELETE FROM Enrollments WHERE CourseId=@Id", new SqlParameter[] { new SqlParameter("@Id", courseId) });
                    DB.ExecuteNonQuery("DELETE FROM CompletedCourses WHERE CourseId=@Id", new SqlParameter[] { new SqlParameter("@Id", courseId) });
                    DB.ExecuteNonQuery("DELETE FROM Lessons WHERE CourseId=@Id", new SqlParameter[] { new SqlParameter("@Id", courseId) });

                    // 2. Delete Course
                    DB.ExecuteNonQuery("DELETE FROM Courses WHERE CourseId=@Id", new SqlParameter[] { new SqlParameter("@Id", courseId) });
                    
                    ShowMessage("Course and related data deleted.", true);
                    BindGrid();
                    ClearForm();
                }
                else
                {
                    ShowMessage("Cannot delete: Course is not in Draft status.", false);
                }
            }
            else if (e.CommandName == "CloseCourse")
            {
                int courseId = Convert.ToInt32(e.CommandArgument);
                int userId = (int)Session["UserId"];
                
                // Ensure only owner can close, and it must be Accepted
                string sql = "UPDATE Courses SET Status = 'Closed' WHERE CourseId = @Id AND CreatedBy = @U AND Status = 'Accepted'";
                int rows = DB.ExecuteNonQuery(sql, new SqlParameter[] { new SqlParameter("@Id", courseId), new SqlParameter("@U", userId) });
                
                if (rows > 0) ShowMessage("Course is now Closed. Students can no longer access it.", true);
                else ShowMessage("Failed to close course.", false);
                
                BindGrid();
            }
            else if (e.CommandName == "OpenCourse")
            {
                int courseId = Convert.ToInt32(e.CommandArgument);
                int userId = (int)Session["UserId"];
                
                // Ensure only owner can open, and it must be Closed
                string sql = "UPDATE Courses SET Status = 'Accepted' WHERE CourseId = @Id AND CreatedBy = @U AND Status = 'Closed'";
                int rows = DB.ExecuteNonQuery(sql, new SqlParameter[] { new SqlParameter("@Id", courseId), new SqlParameter("@U", userId) });
                
                if (rows > 0) ShowMessage("Course is now Reopened and available to students.", true);
                else ShowMessage("Failed to reopen course.", false);
                
                BindGrid();
            }
        }

        protected void gvCourses_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            // Handled in RowCommand
        }
        
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void LoadCourseForEdit(int courseId)
        {
            int userId = (int)Session["UserId"];
            string sql = "SELECT * FROM Courses WHERE CourseId = @Id AND CreatedBy = @U";
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Id", courseId), new SqlParameter("@U", userId) });

            if (dt.Rows.Count > 0)
            {
                DataRow row = dt.Rows[0];
                
                // Only allow edit if Draft
                if (row["Status"].ToString() != "Draft")
                {
                    ShowMessage("This course is " + row["Status"] + " and cannot be edited.", false);
                    return;
                }

                hfCourseId.Value = row["CourseId"].ToString();
                txtTitle.Text = row["Title"].ToString();
                txtDesc.Text = row["Description"].ToString();
                ddlLevel.SelectedValue = row["Level"].ToString();

                // Image handling
                imgPreview.Visible = true;
                imgPreview.ImageUrl = row["ThumbnailPath"].ToString();
                chkRemoveImage.Visible = true;
                chkRemoveImage.Checked = false;

                pnlEditor.GroupingText = "Edit Course: " + row["Title"];
                btnSave.Text = "Update Course";
                btnSave.CssClass = "btn btn-primary";
                btnCancel.Visible = true;
                
                ShowMessage("Editing course. Make changes above.", true);
            }
        }

        private void ClearForm()
        {
            hfCourseId.Value = "";
            txtTitle.Text = "";
            txtDesc.Text = "";
            ddlLevel.SelectedIndex = 0;
            
            imgPreview.Visible = false;
            chkRemoveImage.Visible = false;
            chkRemoveImage.Checked = false;
            
            pnlEditor.GroupingText = "Add New Course";
            btnSave.Text = "Add Course";
            btnSave.CssClass = "btn btn-success";
            btnCancel.Visible = false;
            lblMsg.Text = "";
        }

        private bool IsDraftAndOwner(int courseId, int userId)
        {
            string sql = "SELECT COUNT(*) FROM Courses WHERE CourseId = @Id AND CreatedBy = @U AND Status = 'Draft'";
            int count = (int)DB.ExecuteScalar(sql, new SqlParameter[] { new SqlParameter("@Id", courseId), new SqlParameter("@U", userId) });
            return count > 0;
        }

        private void ShowMessage(string msg, bool isSuccess)
        {
            lblMsg.Text = msg;
            lblMsg.ForeColor = isSuccess ? System.Drawing.Color.Green : System.Drawing.Color.Red;
            lblMsg.CssClass = isSuccess ? "alert alert-success d-block" : "alert alert-danger d-block";
        }
        
        protected string GetStatusBadge(object status)
        {
            string s = (status != null) ? status.ToString() : "Draft";
            string color = "#ffd700"; // Draft (Gold)
            string textColor = "black";
            
            if (s == "Accepted") 
            {
                color = "#2ecc71"; // Green
                textColor = "white";
            }
            else if (s == "PendingReview")
            {
                color = "#3498db"; // Blue
                textColor = "white";
            }
            else if (s == "Rejected")
            {
                color = "#e74c3c"; // Red
                textColor = "white";
            }
            else if (s == "Closed")
            {
                color = "#374151"; // Dark Gray
                textColor = "white";
            }

            return string.Format("<span style='padding:5px 10px; border-radius:10px; background-color:{0}; color:{1}; display:inline-block;'>{2}</span>", color, textColor, s);
        }
    }
}
