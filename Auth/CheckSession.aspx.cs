using System;
using System.Web;
using System.Web.UI;

namespace NoodleLearningSystem
{
    public partial class CheckSession : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // No-cache so this endpoint is never served from browser cache
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetRevalidation(HttpCacheRevalidation.AllCaches);
            Response.Cache.SetExpires(DateTime.UtcNow.AddYears(-1));

            Response.ContentType = "text/plain";

            if (Session["UserId"] == null)
                Response.Write("expired");
            else
                Response.Write("ok");

            Response.End();
        }
    }
}
