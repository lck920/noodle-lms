using System;
using System.Web;
using System.Web.UI;

namespace NoodleLearningSystem
{
    public partial class Logout : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Prevent the browser from caching this response so the Back
            // button cannot restore a stale authenticated page.
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetRevalidation(System.Web.HttpCacheRevalidation.AllCaches);
            Response.Cache.SetExpires(System.DateTime.UtcNow.AddYears(-1));

            // Destroy the server-side session
            Session.Clear();
            Session.Abandon();

            // Expire the ASP.NET session cookie in the browser
            if (Request.Cookies["ASP.NET_SessionId"] != null)
            {
                var sessionCookie = new System.Web.HttpCookie("ASP.NET_SessionId", "");
                sessionCookie.Expires = System.DateTime.Now.AddYears(-1);
                sessionCookie.HttpOnly = true;
                Response.Cookies.Add(sessionCookie);
            }

            Response.Redirect("~/Auth/Login.aspx", true);
        }
    }
}
