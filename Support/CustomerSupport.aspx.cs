using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using NoodleLearningSystem.Include;

namespace NoodleLearningSystem
{
    public partial class CustomerSupport : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Restrict page access to logged in users only (Guest blocked)
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Auth/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                string role = Session["Role"].ToString();
                
                if (role == "Admin")
                {
                    pnlAdmin.Visible = true;
                    LoadAdminStats();
                    BindAllReports();
                }
                else
                {
                    // For Members and Lecturers
                    pnlUser.Visible = true;
                    BindMyReports();
                }
            }
        }

        // ==========================================
        //         MEMBER & LECTURER LOGIC
        // ==========================================
        private void BindMyReports()
        {
            string sql = @"
                SELECT ISNULL(TicketCode, CAST(TicketId AS NVARCHAR)) AS TicketCode,
                       Title, Description, Status, AdminFeedback, CreatedAt
                FROM SupportTickets
                WHERE UserId = @Uid
                ORDER BY CreatedAt DESC";
            
            DataTable dt = DB.ExecuteQuery(sql, new SqlParameter[] { new SqlParameter("@Uid", Session["UserId"]) });
            gvMyReports.DataSource = dt;
            gvMyReports.DataBind();
        }

        protected void btnSubmitTicket_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string title = txtNewTitle.Text.Trim();
            string desc = txtNewDesc.Text.Trim();

            // Enforce limits just in case JS failed
            if (title.Length > 100) title = title.Substring(0, 100);
            if (desc.Length > 500) desc = desc.Substring(0, 500);

            string ticketCode = Include.IdHelper.GenerateTicketCode();

            string sql = @"
                INSERT INTO SupportTickets (TicketCode, UserId, Title, Description, Status, CreatedAt)
                VALUES (@Code, @Uid, @Title, @Desc, 'Review', GETDATE())";

            SqlParameter[] p = {
                new SqlParameter("@Code", ticketCode),
                new SqlParameter("@Uid", Session["UserId"]),
                new SqlParameter("@Title", title),
                new SqlParameter("@Desc", desc)
            };

            DB.ExecuteNonQuery(sql, p);

            txtNewTitle.Text = "";
            txtNewDesc.Text = "";
            
            lblMessage.Text = "Report submitted successfully! The admin will review it shortly.";
            lblMessage.ForeColor = System.Drawing.Color.Green;
            lblMessage.CssClass = "alert alert-success d-block";
            lblMessage.Visible = true;

            BindMyReports();
        }

        // ==========================================
        //               ADMIN LOGIC
        // ==========================================
        private void LoadAdminStats()
        {
            lblStatTotal.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM SupportTickets").ToString();
            lblStatReview.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM SupportTickets WHERE Status='Review'").ToString();
            lblStatUnsolved.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM SupportTickets WHERE Status='Unsolved'").ToString();
            lblStatSolved.Text = DB.ExecuteScalar("SELECT COUNT(*) FROM SupportTickets WHERE Status='Solved'").ToString();
        }

        private void BindAllReports()
        {
            string sql = @"
                SELECT ISNULL(t.TicketCode, CAST(t.TicketId AS NVARCHAR)) AS TicketCode,
                       t.TicketId, t.Title, t.Description, t.Status, t.AdminFeedback, t.CreatedAt, 
                       ISNULL(u.UserCode, CAST(u.UserId AS NVARCHAR)) + ' (' + u.Role + ')' AS UserDisplay,
                       u.FullName, u.Role
                FROM SupportTickets t
                JOIN Users u ON t.UserId = u.UserId
                ORDER BY t.CreatedAt DESC";

            gvAllReports.DataSource = DB.ExecuteQuery(sql);
            gvAllReports.DataBind();
        }

        protected void gvAllReports_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "MarkUnsolved")
            {
                int ticketId = int.Parse(e.CommandArgument.ToString());
                UpdateTicketStatus(ticketId, "Unsolved", null);
                
                ShowAdminMessage($"Ticket #{ticketId} marked as Unsolved.", true);
                RefreshAdminView();
            }
            else if (e.CommandName == "OpenSolveModal")
            {
                // We passed DisplayIndex to get the DataKeys easily
                int rowIndex = int.Parse(e.CommandArgument.ToString());
                
                string ticketId = gvAllReports.DataKeys[rowIndex].Values["TicketId"].ToString();
                string title = gvAllReports.DataKeys[rowIndex].Values["Title"].ToString();
                string desc = gvAllReports.DataKeys[rowIndex].Values["Description"].ToString();

                lblModalTicketId.Text = ticketId;
                lblModalTitle.Text = title;
                lblModalDesc.Text = desc;
                txtAdminFeedback.Text = ""; // clear previous

                pnlSolveModal.Visible = true;
            }
        }

        protected void btnCancelSolve_Click(object sender, EventArgs e)
        {
            pnlSolveModal.Visible = false;
        }

        protected void btnConfirmSolve_Click(object sender, EventArgs e)
        {
            int ticketId = int.Parse(lblModalTicketId.Text);
            string feedback = txtAdminFeedback.Text.Trim();

            if (feedback.Length > 1000) feedback = feedback.Substring(0, 1000);

            UpdateTicketStatus(ticketId, "Solved", feedback);
            
            pnlSolveModal.Visible = false;
            ShowAdminMessage($"Ticket #{ticketId} marked as Solved and feedback sent.", true);
            RefreshAdminView();
        }

        private void UpdateTicketStatus(int ticketId, string status, string feedback)
        {
            string sql = "UPDATE SupportTickets SET Status = @Status, AdminFeedback = ISNULL(@Feedback, AdminFeedback) WHERE TicketId = @Id";
            SqlParameter[] p = {
                new SqlParameter("@Status", status),
                new SqlParameter("@Feedback", (object)feedback ?? DBNull.Value),
                new SqlParameter("@Id", ticketId)
            };
            DB.ExecuteNonQuery(sql, p);
        }

        private void RefreshAdminView()
        {
            BindAllReports();
            LoadAdminStats();
        }

        private void ShowAdminMessage(string msg, bool success)
        {
            lblMessage.Text = msg;
            lblMessage.ForeColor = success ? System.Drawing.Color.Green : System.Drawing.Color.Red;
            lblMessage.CssClass = success ? "alert alert-success d-block" : "alert alert-danger d-block";
            lblMessage.Visible = true;
        }

        // ==========================================
        //               HELPERS
        // ==========================================
        protected string GetStatusBadge(string status)
        {
            switch (status)
            {
                case "Solved":
                    return "<span class=\"status-badge status-solved\">Solved</span>";
                case "Unsolved":
                    return "<span class=\"status-badge status-unsolved\">Unsolved</span>";
                default: 
                    return "<span class=\"status-badge status-review\">Pending Review</span>";
            }
        }
    }
}
