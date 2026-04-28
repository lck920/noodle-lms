using System;
using System.Web.UI;

namespace NoodleLearningSystem
{
    public partial class VirtualLab : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string role = Session["Role"] != null ? Session["Role"].ToString() : "";

                // Member, Lecturer, and Admin all get full lab access
                if (Session["UserId"] != null && (role == "Member" || role == "Admin" || role == "Lecturer"))
                {
                    pnlStudent.Visible = true;
                    pnlGuest.Visible = false;
                }
                else
                {
                    pnlStudent.Visible = false;
                    pnlGuest.Visible = true;
                }
            }
        }
    }
}
