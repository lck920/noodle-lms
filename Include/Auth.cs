using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;

namespace NoodleLearningSystem.Include
{
    public class Hashing
    {
        public static string HashPassword(string password)
        {
            using (SHA256 sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder builder = new StringBuilder();
                foreach (byte b in bytes)
                {
                    builder.Append(b.ToString("x2"));
                }
                return builder.ToString();
            }
        }
    }

    public class AuthGuard
    {
        /// <summary>
        /// Verifies the user is authenticated with the required role.
        /// Also sets HTTP no-cache headers so the browser never serves a
        /// protected page from its history/cache after the user logs out.
        /// </summary>
        public static void Check(string requiredRole, Page page)
        {
            // --- Prevent browser caching of ALL protected pages ---
            page.Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            page.Response.Cache.SetNoStore();
            page.Response.Cache.SetRevalidation(System.Web.HttpCacheRevalidation.AllCaches);
            page.Response.Cache.SetExpires(System.DateTime.UtcNow.AddYears(-1));

            // --- Session check: redirect to Login if not authenticated ---
            if (page.Session["UserId"] == null)
            {
                page.Response.Redirect("~/Auth/Login.aspx", true);
                return;
            }

            string role = page.Session["Role"] as string;

            // Admin pages: only Admins allowed
            if (requiredRole == "Admin" && role != "Admin")
            {
                page.Response.Redirect("~/Default.aspx", true);
                return;
            }

            // Lecturer pages: only Lecturers allowed
            if (requiredRole == "Lecturer" && role != "Lecturer" && role != "Admin")
            {
                page.Response.Redirect("~/Default.aspx", true);
                return;
            }

            // Member pages: Members, Lecturers, and Admins are all allowed
            // (guests are already blocked above by the session check)
        }
    }
}
