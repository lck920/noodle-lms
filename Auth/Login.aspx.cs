using System;
using System.Data;
using System.Data.SqlClient;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] != null)
            {
                Response.Redirect("Default.aspx");
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string pass = txtPassword.Text.Trim();
            string hash = Hashing.HashPassword(pass);
            string selectedRole = rblRole.SelectedValue;

            string sql = "SELECT * FROM Users WHERE Email = @Email AND PasswordHash = @Pass AND Role = @Role";
            SqlParameter[] p = {
                new SqlParameter("@Email", email),
                new SqlParameter("@Pass", hash),
                new SqlParameter("@Role", selectedRole)
            };

            DataTable dt = DB.ExecuteQuery(sql, p);
            if (dt.Rows.Count > 0)
            {
                DataRow dr = dt.Rows[0];
                string role = dr["Role"].ToString();
                bool isApproved = dr.Table.Columns.Contains("IsApproved") && dr["IsApproved"] != DBNull.Value
                                  ? (bool)dr["IsApproved"] : true;
                bool isLocked = dr.Table.Columns.Contains("IsLocked") && dr["IsLocked"] != DBNull.Value
                                ? (bool)dr["IsLocked"] : false;

                // Check if account is locked (non-admin users)
                if (isLocked && role != "Admin")
                {
                    lblMessage.Text = "Your account has been locked. Please contact the administrator.";
                    return;
                }

                // Check if lecturer is pending approval
                if (role == "Lecturer" && !isApproved)
                {
                    lblMessage.Text = "Your account is pending admin approval.";
                    return;
                }

                Session["UserId"] = (int)dr["UserId"];
                Session["Role"] = role;
                Session["FullName"] = dr["FullName"].ToString();

                if (role == "Admin") Response.Redirect("~/Admin/Dashboard.aspx");
                else if (role == "Lecturer") Response.Redirect("~/Lecturer/Dashboard.aspx");
                else Response.Redirect("~/Member/Dashboard.aspx");
            }
            else
            {
                lblMessage.Text = "Invalid email, password, or wrong role selected.";
            }
        }
    }
}
