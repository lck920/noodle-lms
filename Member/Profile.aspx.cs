using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Member
{
    public partial class Profile : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Member", this);
            if (!IsPostBack)
            {
                PopulateDateDropdowns();
                LoadProfile();
            }
        }

        private void PopulateDateDropdowns()
        {
            ddlDay.Items.Add(new ListItem("Day", ""));
            for (int i = 1; i <= 31; i++) ddlDay.Items.Add(new ListItem(i.ToString(), i.ToString()));

            ddlMonth.Items.Add(new ListItem("Month", ""));
            string[] months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" };
            for (int i = 0; i < months.Length; i++) ddlMonth.Items.Add(new ListItem(months[i], (i + 1).ToString()));

            ddlYear.Items.Add(new ListItem("Year", ""));
            int currentYear = DateTime.Now.Year;
            for (int year = currentYear - 13; year >= currentYear - 100; year--) ddlYear.Items.Add(new ListItem(year.ToString(), year.ToString()));
        }

        private void LoadProfile()
        {
            int uid = (int)Session["UserId"];
            DataTable dt = DB.ExecuteQuery("SELECT * FROM Users WHERE UserId=@U", new SqlParameter[] { new SqlParameter("@U", uid) });
            if (dt.Rows.Count > 0)
            {
                DataRow dr = dt.Rows[0];
                txtName.Text = dr["FullName"].ToString();
                txtEmail.Text = dr["Email"].ToString();
                txtPhone.Text = dr["PhoneNumber"].ToString();
                
                string countryCode = dr["CountryCode"].ToString();
                if (ddlCountryCode.Items.FindByValue(countryCode) != null)
                    ddlCountryCode.SelectedValue = countryCode;

                if (dr["DateOfBirth"] != DBNull.Value)
                {
                    DateTime dob = Convert.ToDateTime(dr["DateOfBirth"]);
                    try {
                        ddlDay.SelectedValue = dob.Day.ToString();
                        ddlMonth.SelectedValue = dob.Month.ToString();
                        ddlYear.SelectedValue = dob.Year.ToString();
                    } catch {}
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int uid = (int)Session["UserId"];
            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string countryCode = ddlCountryCode.SelectedValue;
            string confirmPass = txtConfirmPass.Text;

            if (string.IsNullOrEmpty(confirmPass))
            {
                lblMsg.Text = "Please enter your password to save changes.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            // Verify Password
            string sqlPass = "SELECT PasswordHash FROM Users WHERE UserId=@U";
            string storedHash = (string)DB.ExecuteScalar(sqlPass, new SqlParameter[] { new SqlParameter("@U", uid) });
            string inputHash = Hashing.HashPassword(confirmPass);
            
            if (storedHash != inputHash)
            {
                lblMsg.Text = "Incorrect password. Changes not saved.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            DateTime? dob = null;
            if (!string.IsNullOrEmpty(ddlDay.SelectedValue) && !string.IsNullOrEmpty(ddlMonth.SelectedValue) && !string.IsNullOrEmpty(ddlYear.SelectedValue))
            {
                try {
                    dob = new DateTime(int.Parse(ddlYear.SelectedValue), int.Parse(ddlMonth.SelectedValue), int.Parse(ddlDay.SelectedValue));
                } catch {
                    lblMsg.Text = "Invalid Date of Birth.";
                    lblMsg.ForeColor = System.Drawing.Color.Red;
                    return;
                }
            }

            // Check Email Uniqueness (if changed)
            string checkSql = "SELECT COUNT(*) FROM Users WHERE Email = @Email AND UserId != @U";
            int count = (int)DB.ExecuteScalar(checkSql, new SqlParameter[] { new SqlParameter("@Email", email), new SqlParameter("@U", uid) });
            if (count > 0)
            {
                lblMsg.Text = "Email already taken.";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            string sql = @"UPDATE Users SET FullName=@N, Email=@E, PhoneNumber=@P, CountryCode=@C, DateOfBirth=@D WHERE UserId=@U";
            
            DB.ExecuteNonQuery(sql, new SqlParameter[] {
                new SqlParameter("@N", name),
                new SqlParameter("@E", email),
                new SqlParameter("@P", phone),
                new SqlParameter("@C", countryCode),
                new SqlParameter("@D", (object)dob ?? DBNull.Value),
                new SqlParameter("@U", uid)
            });

            Session["FullName"] = name;
            lblMsg.Text = "Profile updated successfully!";
            lblMsg.ForeColor = System.Drawing.Color.Green;
            txtConfirmPass.Text = ""; // Clear password field
        }
    }
}
