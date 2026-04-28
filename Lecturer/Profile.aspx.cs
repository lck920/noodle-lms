using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Lecturer
{
    public partial class Profile : System.Web.UI.Page
    {
        protected global::System.Web.UI.WebControls.TextBox txtName;
        protected global::System.Web.UI.WebControls.TextBox txtEmail;
        protected global::System.Web.UI.WebControls.TextBox txtCurrentPass;
        protected global::System.Web.UI.WebControls.TextBox txtNewPass;
        protected global::System.Web.UI.WebControls.TextBox txtConfirmNewPass;
        protected global::System.Web.UI.WebControls.Button btnSave;
        protected global::System.Web.UI.WebControls.Label lblMsg;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "Lecturer")
            {
               Response.Redirect("~/Auth/Login.aspx");
            }

            if (!IsPostBack)
            {
                int uid = (int)Session["UserId"];
                DataTable dt = DB.ExecuteQuery("SELECT * FROM Users WHERE UserId=@U", new SqlParameter[] { new SqlParameter("@U", uid) });
                if (dt.Rows.Count > 0)
                {
                    txtName.Text = dt.Rows[0]["FullName"].ToString();
                    txtEmail.Text = dt.Rows[0]["Email"].ToString();
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int uid = (int)Session["UserId"];
            string currentPass = txtCurrentPass.Text;
            string newPass = txtNewPass.Text;
            string confirmNewPass = txtConfirmNewPass.Text;

            if (string.IsNullOrEmpty(currentPass))
            {
                lblMsg.Text = "Please enter your current password to change it.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            // Verify Current Password
            string sqlPass = "SELECT PasswordHash FROM Users WHERE UserId=@U";
            string storedHash = (string)DB.ExecuteScalar(sqlPass, new SqlParameter[] { new SqlParameter("@U", uid) });
            string inputHash = Hashing.HashPassword(currentPass);

            if (storedHash != inputHash)
            {
                lblMsg.Text = "Incorrect current password. Changes not saved.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            if (string.IsNullOrEmpty(newPass) || string.IsNullOrEmpty(confirmNewPass))
            {
                lblMsg.Text = "Please enter and confirm your new password.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            if (newPass != confirmNewPass)
            {
                lblMsg.Text = "New passwords do not match.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            if (newPass.Length < 6)
            {
                lblMsg.Text = "New password must be at least 6 characters.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            string newHash = Hashing.HashPassword(newPass);
            DB.ExecuteNonQuery("UPDATE Users SET PasswordHash=@P WHERE UserId=@U", new SqlParameter[] {
                new SqlParameter("@P", newHash),
                new SqlParameter("@U", uid)
            });

            // Set the session flag
            Session["NeedsPasswordChange"] = false; 

            lblMsg.Text = "Password updated successfully!";
            lblMsg.ForeColor = System.Drawing.Color.Green;
            
            // Clear password fields
            txtCurrentPass.Text = "";
            txtNewPass.Text = "";
            txtConfirmNewPass.Text = "";
        }
    }
}
