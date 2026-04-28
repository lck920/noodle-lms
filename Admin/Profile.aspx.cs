using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Admin
{
    public partial class Profile : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Admin", this);
            if (!IsPostBack)
            {
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            int uid = (int)Session["UserId"];
            DataTable dt = DB.ExecuteQuery("SELECT FullName, Email FROM Users WHERE UserId=@U", new SqlParameter[] { new SqlParameter("@U", uid) });
            if (dt.Rows.Count > 0)
            {
                DataRow dr = dt.Rows[0];
                txtName.Text = dr["FullName"].ToString();
                txtEmail.Text = dr["Email"].ToString();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int uid = (int)Session["UserId"];
            string name = txtName.Text.Trim();
            string currentPass = txtCurrentPass.Text;
            string newPass = txtNewPass.Text;
            string confirmNewPass = txtConfirmNewPass.Text;

            if (string.IsNullOrEmpty(currentPass))
            {
                lblMsg.Text = "Please enter your current password to save changes.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            if (string.IsNullOrEmpty(name))
            {
                lblMsg.Text = "Full Name cannot be empty.";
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

            string sqlUpdate = "UPDATE Users SET FullName=@N";
            System.Collections.Generic.List<SqlParameter> sqlParams = new System.Collections.Generic.List<SqlParameter>();
            sqlParams.Add(new SqlParameter("@N", name));
            sqlParams.Add(new SqlParameter("@U", uid));

            // Optional Password Change
            if (!string.IsNullOrEmpty(newPass) || !string.IsNullOrEmpty(confirmNewPass))
            {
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
                sqlUpdate += ", PasswordHash=@P";
                sqlParams.Add(new SqlParameter("@P", newHash));
                
                // Set the session flag, just in case other parts of the app use it
                Session["NeedsPasswordChange"] = false; 
            }

            sqlUpdate += " WHERE UserId=@U";

            DB.ExecuteNonQuery(sqlUpdate, sqlParams.ToArray());

            Session["FullName"] = name;
            lblMsg.Text = "Profile updated successfully!";
            lblMsg.ForeColor = System.Drawing.Color.Green;
            
            // Clear password fields
            txtCurrentPass.Text = "";
            txtNewPass.Text = "";
            txtConfirmNewPass.Text = "";
        }
    }
}
