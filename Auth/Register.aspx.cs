using System;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                PopulateDateDropdowns();
            }
        }

        private void PopulateDateDropdowns()
        {
            // Day dropdown (1-31)
            ddlDay.Items.Add(new ListItem("Day", ""));
            for (int i = 1; i <= 31; i++)
            {
                ddlDay.Items.Add(new ListItem(i.ToString(), i.ToString()));
            }

            // Month dropdown
            ddlMonth.Items.Add(new ListItem("Month", ""));
            string[] months = { "January", "February", "March", "April", "May", "June", 
                              "July", "August", "September", "October", "November", "December" };
            for (int i = 0; i < months.Length; i++)
            {
                ddlMonth.Items.Add(new ListItem(months[i], (i + 1).ToString()));
            }

            // Year dropdown (current year - 100 to current year - 13)
            ddlYear.Items.Add(new ListItem("Year", ""));
            int currentYear = DateTime.Now.Year;
            for (int year = currentYear - 13; year >= currentYear - 100; year--)
            {
                ddlYear.Items.Add(new ListItem(year.ToString(), year.ToString()));
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string pass = txtPass.Text;
            
            if (pass != txtConfirm.Text)
            {
                lblMsg.Text = "Passwords do not match.";
                return;
            }

            string hash = Hashing.HashPassword(pass);
            string countryCode = ddlCountryCode.SelectedValue;
            string phone = txtPhone.Text.Trim();

            // Handle date of birth (optional)
            DateTime? dateOfBirth = null;
            if (!string.IsNullOrEmpty(ddlDay.SelectedValue) && 
                !string.IsNullOrEmpty(ddlMonth.SelectedValue) && 
                !string.IsNullOrEmpty(ddlYear.SelectedValue))
            {
                try
                {
                    int day = int.Parse(ddlDay.SelectedValue);
                    int month = int.Parse(ddlMonth.SelectedValue);
                    int year = int.Parse(ddlYear.SelectedValue);
                    dateOfBirth = new DateTime(year, month, day);

                    // Validate age (must be at least 13 years old)
                    int age = DateTime.Now.Year - dateOfBirth.Value.Year;
                    if (DateTime.Now < dateOfBirth.Value.AddYears(age)) age--;

                    if (age < 13)
                    {
                        lblMsg.Text = "You must be at least 13 years old to register.";
                        return;
                    }
                }
                catch
                {
                    lblMsg.Text = "Invalid date of birth. Please check your selection.";
                    return;
                }
            }

            // Check if email exists
            string checkSql = "SELECT COUNT(*) FROM Users WHERE Email = @Email";
            int count = (int)DB.ExecuteScalar(checkSql, new SqlParameter[] { new SqlParameter("@Email", email) });

            if (count > 0)
            {
                lblMsg.Text = "Email already registered. Please use a different email or login.";
                return;
            }

            // Generate unique display code
            string userCode = IdHelper.GenerateUserCode("Member");

            // Insert new user with selected role
            string sql = @"INSERT INTO Users (FullName, Email, PasswordHash, CountryCode, PhoneNumber, DateOfBirth, Role, UserCode) 
                          VALUES (@Name, @Email, @Hash, @CountryCode, @Phone, @DOB, @Role, @UserCode)";
            
            SqlParameter[] parameters = {
                new SqlParameter("@Name", name),
                new SqlParameter("@Email", email),
                new SqlParameter("@Hash", hash),
                new SqlParameter("@CountryCode", countryCode),
                new SqlParameter("@Phone", phone),
                new SqlParameter("@DOB", (object)dateOfBirth ?? DBNull.Value),
                new SqlParameter("@Role", "Member"),  // Always Member for this page
                new SqlParameter("@UserCode", userCode)
            };

            try
            {
                DB.ExecuteNonQuery(sql, parameters);
                // Redirect to login page after successful registration
                Response.Redirect("Login.aspx?msg=registered");
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Registration failed. Please try again. Error: " + ex.Message;
            }
        }
    }
}
