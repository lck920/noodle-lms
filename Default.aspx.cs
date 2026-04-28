using System;
using System.Data;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadFeatured();
            }
        }

        private void LoadFeatured()
        {
            string sql = "SELECT TOP 3 * FROM Courses WHERE Status = 'Accepted'";
            DataTable dt = DB.ExecuteQuery(sql);
            rptFeatured.DataSource = dt;
            rptFeatured.DataBind();
        }
    }
}
