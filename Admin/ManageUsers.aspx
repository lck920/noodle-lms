<%@ Page Title="Manage Users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ManageUsers.aspx.cs" Inherits="NoodleLearningSystem.Admin.ManageUsers" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .user-search-bar {
                display: flex;
                align-items: center;
                gap: 10px;
                margin-bottom: 20px;
                flex-wrap: wrap;
            }

            .user-search-bar .form-control {
                max-width: 320px;
                flex: 1;
            }

            .status-badge {
                display: inline-block;
                padding: 4px 12px;
                border-radius: 4px;
                font-family: 'Space Mono', monospace;
                font-size: 0.72rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                border: 1.5px solid #000;
            }

            .status-normal {
                background: #d1fae5;
                color: #065f46;
                border-color: #059669;
            }

            .status-locked {
                background: #fee2e2;
                color: #991b1b;
                border-color: #dc2626;
            }

            .status-pending {
                background: #fef3c7;
                color: #92400e;
                border-color: #d97706;
            }

            .role-tag {
                display: inline-block;
                padding: 3px 10px;
                border-radius: 4px;
                font-family: 'Space Mono', monospace;
                font-size: 0.7rem;
                font-weight: 700;
                border: 1.5px solid #000;
                background: #f3f4f6;
                color: #374151;
            }

            .user-stats {
                display: flex;
                gap: 16px;
                margin-bottom: 24px;
                flex-wrap: wrap;
            }

            .user-stat-card {
                flex: 1;
                min-width: 130px;
                background: var(--white);
                border: 2px solid var(--border);
                border-radius: 10px;
                box-shadow: 3px 3px 0 #000;
                padding: 16px 18px;
                text-align: center;
            }

            .user-stat-num {
                font-family: 'Space Mono', monospace;
                font-size: 1.8rem;
                font-weight: 700;
                color: var(--primary);
            }

            .user-stat-lbl {
                font-family: 'Space Mono', monospace;
                font-size: 0.7rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #6b7280;
                margin-top: 4px;
            }

            /* ── Pending Lecturer Approval Panel ── */
            .pending-panel {
                margin-top: 32px;
                border: 2.5px solid #d97706;
                border-radius: 12px;
                box-shadow: 4px 4px 0 #92400e;
                background: #fffbeb;
                overflow: hidden;
            }

            .pending-panel-header {
                background: #d97706;
                color: #fff;
                padding: 14px 20px;
                display: flex;
                align-items: center;
                gap: 10px;
            }

            .pending-panel-header h2 {
                font-family: 'Space Mono', monospace;
                font-size: 1rem;
                font-weight: 700;
                margin: 0;
                text-transform: uppercase;
                letter-spacing: 0.06em;
            }

            .pending-badge-count {
                background: #fff;
                color: #92400e;
                font-family: 'Space Mono', monospace;
                font-size: 0.75rem;
                font-weight: 700;
                padding: 2px 10px;
                border-radius: 20px;
            }

            .pending-panel-body {
                padding: 20px;
            }

            .pending-empty-msg {
                text-align: center;
                padding: 32px 0;
                font-family: 'Space Mono', monospace;
                font-size: 0.85rem;
                color: #78716c;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div class="page-header">
            <div>
                <h1>User Management</h1>
                <p style="margin: 4px 0 0; color: #6b7280; font-size: 0.9rem;">
                    View approved users, manage account status, and approve pending lecturer registrations.
                </p>
            </div>
        </div>

        <%-- Summary Stats --%>
            <div class="user-stats">
                <div class="user-stat-card">
                    <div class="user-stat-num">
                        <asp:Label ID="lblTotalUsers" runat="server" Text="0"></asp:Label>
                    </div>
                    <div class="user-stat-lbl">Total Users</div>
                </div>
                <div class="user-stat-card">
                    <div class="user-stat-num">
                        <asp:Label ID="lblTotalStudents" runat="server" Text="0"></asp:Label>
                    </div>
                    <div class="user-stat-lbl">Students</div>
                </div>
                <div class="user-stat-card">
                    <div class="user-stat-num">
                        <asp:Label ID="lblTotalLecturers" runat="server" Text="0"></asp:Label>
                    </div>
                    <div class="user-stat-lbl">Lecturers</div>
                </div>
                <div class="user-stat-card">
                    <div class="user-stat-num" style="color: var(--danger);">
                        <asp:Label ID="lblLockedCount" runat="server" Text="0"></asp:Label>
                    </div>
                    <div class="user-stat-lbl">Locked</div>
                </div>
                <div class="user-stat-card">
                    <div class="user-stat-num" style="color: #d97706;">
                        <asp:Label ID="lblPendingCount" runat="server" Text="0"></asp:Label>
                    </div>
                    <div class="user-stat-lbl">Pending Approval</div>
                </div>
            </div>

            <%-- ════ ACTIVE USERS PANEL (pending-approval lecturers excluded) ════ --%>
                <div class="panel-box">
                    <div class="user-search-bar">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control"
                            placeholder="Search by name, email or role..."></asp:TextBox>
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn"
                            OnClick="btnSearch_Click" />
                        <asp:Button ID="btnShowAll" runat="server" Text="Show All" CssClass="btn"
                            OnClick="btnShowAll_Click" />
                    </div>

                    <asp:Label ID="lblMsg" runat="server" Visible="false"
                        style="margin-bottom:12px; display:block; font-family:'Space Mono',monospace; font-size:0.82rem;">
                    </asp:Label>

                    <asp:GridView ID="gvUsers" runat="server" CssClass="table" AutoGenerateColumns="False"
                        DataKeyNames="UserId" OnRowDeleting="gvUsers_RowDeleting" OnRowCommand="gvUsers_RowCommand"
                        GridLines="None" EmptyDataText="No approved users found.">
                        <Columns>
                            <asp:BoundField DataField="UserId" HeaderText="ID" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />

                            <asp:TemplateField HeaderText="Role">
                                <ItemTemplate>
                                    <span class="role-tag">
                                        <%# Eval("Role") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <%# GetStatusBadge(Eval("IsLocked")) %>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnLock" runat="server" CommandName="LockUser"
                                        CommandArgument='<%# Eval("UserId") %>' CssClass="btn btn-sm btn-danger"
                                        Text="Lock"
                                        Visible='<%# !(bool)Eval("IsLocked") && Eval("UserId").ToString() != Session["UserId"].ToString() %>'
                                        OnClientClick="return confirm('Lock this account? The user will not be able to login.');">
                                    </asp:LinkButton>

                                    <asp:LinkButton ID="btnUnlock" runat="server" CommandName="UnlockUser"
                                        CommandArgument='<%# Eval("UserId") %>' CssClass="btn btn-sm btn-success"
                                        Text="Unlock" Visible='<%# (bool)Eval("IsLocked") %>'
                                        OnClientClick="return confirm('Unlock this account?');">
                                    </asp:LinkButton>

                                    &nbsp;
                                    <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete"
                                        CommandArgument='<%# Eval("UserId") %>' CssClass="btn btn-sm" Text="Delete"
                                        style="background:#111827; color:#fff; border-color:#000;"
                                        Visible='<%# Eval("UserId").ToString() != Session["UserId"].ToString() %>'
                                        OnClientClick="return confirm('Delete this user permanently?');">
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>

                <%-- ════ PENDING LECTURER APPROVALS PANEL ════ --%>
                    <div class="pending-panel">
                        <div class="pending-panel-header">
                            <span style="font-size:1.2rem;">&#9888;</span>
                            <h2>Pending Lecturer Approvals</h2>
                            <span class="pending-badge-count">
                                <asp:Label ID="lblPendingCount2" runat="server" Text="0"></asp:Label> waiting
                            </span>
                        </div>
                        <div class="pending-panel-body">

                            <asp:Label ID="lblPendingMsg" runat="server" Visible="false"
                                style="margin-bottom:12px; display:block; font-family:'Space Mono',monospace; font-size:0.82rem;">
                            </asp:Label>

                            <%-- Full details of each pending lecturer (password excluded) --%>
                                <asp:GridView ID="gvPending" runat="server" CssClass="table" AutoGenerateColumns="False"
                                    DataKeyNames="UserId" OnRowCommand="gvPending_RowCommand" GridLines="None"
                                    EmptyDataText="No pending lecturer accounts at this time.">
                                    <EmptyDataRowStyle CssClass="pending-empty-msg" />
                                    <Columns>
                                        <asp:BoundField DataField="UserId" HeaderText="ID" />
                                        <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                                        <asp:BoundField DataField="Email" HeaderText="Email" />
                                        <asp:BoundField DataField="PhoneNumber" HeaderText="Phone"
                                            NullDisplayText="-" />
                                        <asp:BoundField DataField="RegisteredDate" HeaderText="Applied On"
                                            DataFormatString="{0:dd MMM yyyy}" NullDisplayText="-" />

                                        <asp:TemplateField HeaderText="Approval Status">
                                            <ItemTemplate>
                                                <span class="status-badge status-pending">Pending</span>
                                            </ItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="btnApprove" runat="server"
                                                    CommandName="ApproveLecturer"
                                                    CommandArgument='<%# Eval("UserId") %>'
                                                    CssClass="btn btn-sm btn-success" Text="&#10003; Approve"
                                                    OnClientClick="return confirm('Approve this lecturer? They can log in immediately.');">
                                                </asp:LinkButton>
                                                &nbsp;
                                                <asp:LinkButton ID="btnReject" runat="server"
                                                    CommandName="RejectLecturer" CommandArgument='<%# Eval("UserId") %>'
                                                    CssClass="btn btn-sm btn-danger" Text="&#10007; Reject &amp; Delete"
                                                    OnClientClick="return confirm('Reject and permanently delete this lecturer application?');">
                                                </asp:LinkButton>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>

                        </div>
                    </div>

    </asp:Content>