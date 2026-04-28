using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem.Admin
{
    public partial class ManageUsers : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.Check("Admin", this);

            if (!IsPostBack)
            {
                BindGrid();
                BindPending();
                LoadStats();
            }
        }

        // ──────────────────────────────────────────────────────────────
        //  Stats
        // ──────────────────────────────────────────────────────────────
        private void LoadStats()
        {
            // Count only users that are fully approved
            lblTotalUsers.Text     = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role <> 'Admin' AND ISNULL(IsApproved,1)=1").ToString();
            lblTotalStudents.Text  = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role = 'Member'").ToString();
            lblTotalLecturers.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role = 'Lecturer' AND ISNULL(IsApproved,1)=1").ToString();
            lblLockedCount.Text    = DB.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE ISNULL(IsLocked,0)=1").ToString();

            string pendingCount = DB.ExecuteScalar(
                "SELECT COUNT(*) FROM Users WHERE Role='Lecturer' AND ISNULL(IsApproved,1)=0").ToString();
            lblPendingCount.Text  = pendingCount;
            lblPendingCount2.Text = pendingCount;
        }

        // ──────────────────────────────────────────────────────────────
        //  Active users grid  (pending lecturers excluded)
        // ──────────────────────────────────────────────────────────────
        private void BindGrid(string filter = null)
        {
            string sql;
            SqlParameter[] p = null;

            // Exclude any Lecturer whose IsApproved = 0 (still pending)
            string baseWhere = "WHERE NOT (Role='Lecturer' AND ISNULL(IsApproved,1)=0)";

            if (!string.IsNullOrWhiteSpace(filter))
            {
                sql = $@"SELECT UserId, FullName, Email, Role, ISNULL(IsLocked,0) AS IsLocked
                         FROM Users
                         {baseWhere}
                           AND (FullName LIKE @Q OR Email LIKE @Q OR Role LIKE @Q)
                         ORDER BY UserId";
                p = new SqlParameter[] { new SqlParameter("@Q", "%" + filter + "%") };
            }
            else
            {
                sql = $@"SELECT UserId, FullName, Email, Role, ISNULL(IsLocked,0) AS IsLocked
                         FROM Users
                         {baseWhere}
                         ORDER BY UserId";
            }

            gvUsers.DataSource = DB.ExecuteQuery(sql, p);
            gvUsers.DataBind();
        }

        // ──────────────────────────────────────────────────────────────
        //  Pending lecturers grid
        // ──────────────────────────────────────────────────────────────
        private void BindPending()
        {
            string sql = @"SELECT UserId, FullName, Email,
                                  ISNULL(PhoneNumber,'–')     AS PhoneNumber,
                                  RegisteredDate
                           FROM Users
                           WHERE Role = 'Lecturer' AND ISNULL(IsApproved,1) = 0
                           ORDER BY RegisteredDate ASC";

            DataTable dt = DB.ExecuteQuery(sql);
            gvPending.DataSource = dt;
            gvPending.DataBind();
        }

        // ──────────────────────────────────────────────────────────────
        //  Search buttons
        // ──────────────────────────────────────────────────────────────
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindGrid(txtSearch.Text.Trim());
        }

        protected void btnShowAll_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            BindGrid();
        }

        // ──────────────────────────────────────────────────────────────
        //  Active users grid commands (Lock / Unlock / Delete)
        // ──────────────────────────────────────────────────────────────
        protected void gvUsers_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = (int)gvUsers.DataKeys[e.RowIndex].Value;
            if (id == (int)Session["UserId"]) return;

            DB.ExecuteNonQuery("DELETE FROM Users WHERE UserId=@Id",
                new SqlParameter[] { new SqlParameter("@Id", id) });
            BindGrid(txtSearch.Text.Trim());
            BindPending();
            LoadStats();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "LockUser" || e.CommandName == "UnlockUser")
            {
                int id     = int.Parse(e.CommandArgument.ToString());
                bool lockIt = (e.CommandName == "LockUser");

                DB.ExecuteNonQuery("UPDATE Users SET IsLocked=@Lock WHERE UserId=@Id",
                    new SqlParameter[] {
                        new SqlParameter("@Lock", lockIt ? 1 : 0),
                        new SqlParameter("@Id",   id)
                    });
                BindGrid(txtSearch.Text.Trim());
                LoadStats();

                lblMsg.Text      = lockIt ? "Account locked successfully." : "Account unlocked successfully.";
                lblMsg.Visible   = true;
                lblMsg.ForeColor = lockIt ? System.Drawing.Color.Red : System.Drawing.Color.Green;
            }
        }

        // ──────────────────────────────────────────────────────────────
        //  Pending lecturers grid commands (Approve / Reject)
        // ──────────────────────────────────────────────────────────────
        protected void gvPending_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id = int.Parse(e.CommandArgument.ToString());

            if (e.CommandName == "ApproveLecturer")
            {
                DB.ExecuteNonQuery("UPDATE Users SET IsApproved=1 WHERE UserId=@Id",
                    new SqlParameter[] { new SqlParameter("@Id", id) });

                ShowPendingMessage("Lecturer account approved. They can now log in.", true);
            }
            else if (e.CommandName == "RejectLecturer")
            {
                DB.ExecuteNonQuery("DELETE FROM Users WHERE UserId=@Id AND Role='Lecturer'",
                    new SqlParameter[] { new SqlParameter("@Id", id) });

                ShowPendingMessage("Lecturer application rejected and removed.", false);
            }

            BindGrid(txtSearch.Text.Trim());
            BindPending();
            LoadStats();
        }

        // ──────────────────────────────────────────────────────────────
        //  Helpers
        // ──────────────────────────────────────────────────────────────
        protected string GetStatusBadge(object isLocked)
        {
            bool locked = isLocked != DBNull.Value && (bool)isLocked;
            return locked
                ? "<span class=\"status-badge status-locked\">Locked</span>"
                : "<span class=\"status-badge status-normal\">Active</span>";
        }

        private void ShowPendingMessage(string msg, bool success)
        {
            lblPendingMsg.Text      = msg;
            lblPendingMsg.Visible   = true;
            lblPendingMsg.ForeColor = success ? System.Drawing.Color.Green : System.Drawing.Color.Red;
        }
    }
}
