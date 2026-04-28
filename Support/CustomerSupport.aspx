<%@ Page Title="Customer Support" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CustomerSupport.aspx.cs" Inherits="NoodleLearningSystem.CustomerSupport" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .support-header {
                margin-bottom: 24px;
            }

            .support-stats {
                display: flex;
                gap: 16px;
                margin-bottom: 24px;
                flex-wrap: wrap;
            }

            .stat-card {
                flex: 1;
                min-width: 140px;
                background: var(--white);
                border: 2px solid var(--border);
                border-radius: 10px;
                box-shadow: 3px 3px 0 #000;
                padding: 16px 18px;
                text-align: center;
            }

            .stat-num {
                font-family: 'Space Mono', monospace;
                font-size: 1.8rem;
                font-weight: 700;
                color: var(--primary);
            }

            .stat-lbl {
                font-family: 'Space Mono', monospace;
                font-size: 0.7rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #6b7280;
                margin-top: 4px;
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

            .status-review {
                background: #fef3c7;
                color: #92400e;
                border-color: #d97706;
            }

            /* Amber */
            .status-solved {
                background: #d1fae5;
                color: #065f46;
                border-color: #059669;
            }

            /* Green */
            .status-unsolved {
                background: #fee2e2;
                color: #991b1b;
                border-color: #dc2626;
            }

            /* Red */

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

            .feedback-box {
                background: #f8fafc;
                border-left: 4px solid var(--primary);
                padding: 12px;
                margin-top: 8px;
                font-size: 0.9rem;
                color: #334155;
                white-space: pre-wrap;
            }

            .desc-box {
                max-width: 320px;
                word-wrap: break-word;
                overflow-wrap: break-word;
                white-space: normal;
                font-size: 0.85rem;
                color: #4b5563;
                text-align: left;
                margin-top: 4px;
                line-height: 1.5;
            }

            /* Modal for Admin Feedback */
            .modal-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0, 0, 0, 0.5);
                z-index: 999;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .modal-box {
                background: #fff;
                border: 3px solid #000;
                border-radius: 12px;
                padding: 24px;
                box-shadow: 8px 8px 0 #000;
                width: 90%;
                max-width: 500px;
                position: relative;
            }

            .modal-box h3 {
                margin-top: 0;
                font-family: 'Space Mono', monospace;
                margin-bottom: 12px;
            }

            .modal-problem {
                background: #f1f5f9;
                padding: 12px;
                border-radius: 6px;
                border: 1px solid #cbd5e1;
                margin-bottom: 16px;
                font-size: 0.9rem;
                color: #475569;
                text-align: left;
            }

            .char-counter {
                font-size: 0.75rem;
                color: #6b7280;
                font-family: 'Space Mono', monospace;
                text-align: right;
                display: block;
                margin-top: 4px;
            }
        </style>

        <script>
            function checkCharLength(txt, maxLen, counterId) {
                var len = txt.value.length;
                if (len > maxLen) {
                    txt.value = txt.value.substring(0, maxLen);
                    len = maxLen;
                }
                document.getElementById(counterId).innerText = len + "/" + maxLen + " chars";
            }
        </script>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <asp:Label ID="lblMessage" runat="server" Visible="false"
            style="margin-bottom:12px; display:block; padding: 10px; border-radius: 6px; font-family:'Space Mono',monospace; font-size:0.9rem;">
        </asp:Label>

        <%--==========================================--%>
            <%-- ADMINISTRATOR VIEW --%>
                <%--==========================================--%>
                    <asp:Panel ID="pnlAdmin" runat="server" Visible="false">
                        <div class="support-header">
                            <h1>Customer Support Dashboard</h1>
                            <p style="color: #6b7280;">Manage and resolve user reports.</p>
                        </div>

                        <div class="support-stats">
                            <div class="stat-card">
                                <div class="stat-num">
                                    <asp:Label ID="lblStatTotal" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-lbl">Total Reports</div>
                            </div>
                            <div class="stat-card">
                                <div class="stat-num" style="color: #d97706;">
                                    <asp:Label ID="lblStatReview" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-lbl">Pending Review</div>
                            </div>
                            <div class="stat-card">
                                <div class="stat-num" style="color: #dc2626;">
                                    <asp:Label ID="lblStatUnsolved" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-lbl">Unsolved</div>
                            </div>
                            <div class="stat-card">
                                <div class="stat-num" style="color: #059669;">
                                    <asp:Label ID="lblStatSolved" runat="server" Text="0"></asp:Label>
                                </div>
                                <div class="stat-lbl">Solved</div>
                            </div>
                        </div>

                        <div class="panel-box">
                            <h2 style="font-family:'Space Mono',monospace; font-size:1.2rem; margin-top:0;">All Reports
                            </h2>

                            <asp:GridView ID="gvAllReports" runat="server" CssClass="table" AutoGenerateColumns="false"
                                DataKeyNames="TicketId, Title, Description" OnRowCommand="gvAllReports_RowCommand"
                                GridLines="None" EmptyDataText="No support reports submitted yet.">
                                <Columns>
                                    <asp:TemplateField HeaderText="ID" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Width="130px">
                                        <ItemTemplate>
                                            <span
                                                style="font-family:'Space Mono',monospace; font-size:0.78rem; color:#374151; font-weight:700; word-break:break-all;">
                                                <%# Eval("TicketCode") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="User" ItemStyle-VerticalAlign="Top">
                                        <ItemTemplate>
                                            <strong>
                                                <%# Eval("FullName") %>
                                            </strong><br />
                                            <span class="role-tag" style="margin-top:4px;">
                                                <%# Eval("Role") %>
                                            </span>
                                            <div
                                                style="font-family:'Space Mono',monospace; font-size:0.7rem; color:#6b7280; margin-top:4px;">
                                                <%# Eval("UserDisplay") %>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Issue Details" ItemStyle-HorizontalAlign="Left"
                                        ItemStyle-VerticalAlign="Top">
                                        <ItemTemplate>
                                            <strong style="color:var(--primary);">
                                                <%# Eval("Title") %>
                                            </strong>
                                            <div class="desc-box">
                                                <%# Eval("Description") %>
                                            </div>
                                            <small
                                                style="color:#6b7280; font-family:'Space Mono',monospace; display:block; margin-top:4px;">
                                                <%# Eval("CreatedAt", "{0:dd MMM yyyy, HH:mm}" ) %>
                                            </small>

                                            <%-- Show feedback if it's solved --%>
                                                <asp:Panel runat="server"
                                                    Visible='<%# Eval("AdminFeedback") != DBNull.Value && Eval("AdminFeedback").ToString().Trim() != "" %>'>
                                                    <div class="feedback-box">
                                                        <strong>Admin Feedback:</strong>
                                                        <br />
                                                        <%# Eval("AdminFeedback") %>
                                                    </div>
                                                </asp:Panel>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Status" ItemStyle-VerticalAlign="Top">
                                        <ItemTemplate>
                                            <%# GetStatusBadge(Eval("Status").ToString()) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Actions" ItemStyle-VerticalAlign="Top">
                                        <ItemTemplate>
                                            <div style="display:flex; gap: 8px; flex-direction:column;">
                                                <%-- "Review" is default. So only show actions if it's not solved --%>
                                                    <asp:LinkButton ID="btnMarkSolved" runat="server"
                                                        CommandName="OpenSolveModal"
                                                        CommandArgument='<%# Container.DisplayIndex %>'
                                                        CssClass="btn btn-sm btn-success" Text="Mark Solved"
                                                        Visible='<%# Eval("Status").ToString() != "Solved" %>'>
                                                    </asp:LinkButton>

                                                    <asp:LinkButton ID="btnMarkUnsolved" runat="server"
                                                        CommandName="MarkUnsolved"
                                                        CommandArgument='<%# Eval("TicketId") %>'
                                                        CssClass="btn btn-sm btn-danger" Text="Mark Unsolved"
                                                        Visible='<%# Eval("Status").ToString() != "Unsolved" && Eval("Status").ToString() != "Solved" %>'
                                                        OnClientClick="return confirm('Mark this issue as Unsolved? No feedback will be required.');">
                                                    </asp:LinkButton>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>

                        <%-- Modal for Admin Feedback when solving a ticket --%>
                            <asp:Panel ID="pnlSolveModal" runat="server" Visible="false" CssClass="modal-overlay">
                                <div class="modal-box">
                                    <h3>Solve Ticket #<asp:Label ID="lblModalTicketId" runat="server"></asp:Label>
                                    </h3>

                                    <div class="modal-problem">
                                        <strong>
                                            <asp:Label ID="lblModalTitle" runat="server"></asp:Label>
                                        </strong>
                                        <p style="margin: 4px 0 0;">
                                            <asp:Label ID="lblModalDesc" runat="server"></asp:Label>
                                        </p>
                                    </div>

                                    <div class="form-group">
                                        <label>Leave Feedback to User:</label>
                                        <asp:TextBox ID="txtAdminFeedback" runat="server" TextMode="MultiLine" Rows="4"
                                            CssClass="form-control" placeholder="Type your solution or feedback here..."
                                            onkeyup="checkCharLength(this, 1000, 'lblFeedbackCounter')"></asp:TextBox>
                                        <span id="lblFeedbackCounter" class="char-counter">0/1000 chars</span>
                                    </div>

                                    <div style="display: flex; gap: 10px; margin-top: 16px;">
                                        <asp:Button ID="btnConfirmSolve" runat="server" Text="Submit & Solve"
                                            CssClass="btn" style="flex:1;" OnClick="btnConfirmSolve_Click" />
                                        <asp:Button ID="btnCancelSolve" runat="server" Text="Cancel"
                                            CssClass="btn btn-outline" style="flex:1;" OnClick="btnCancelSolve_Click"
                                            CausesValidation="false" />
                                    </div>
                                </div>
                            </asp:Panel>
                    </asp:Panel>


                    <%--==========================================--%>
                        <%-- MEMBER & LECTURER VIEW --%>
                            <%--==========================================--%>
                                <asp:Panel ID="pnlUser" runat="server" Visible="false">
                                    <div class="support-header">
                                        <h1>Customer Support</h1>
                                        <p style="color: #6b7280;">Submit a report to the administrators or check your
                                            past tickets.</p>
                                    </div>

                                    <div style="display: flex; gap: 24px; flex-wrap: wrap;">

                                        <%-- Submit Form --%>
                                            <div class="panel-box" style="flex: 1; min-width: 300px;">
                                                <h2
                                                    style="font-family:'Space Mono',monospace; font-size:1.2rem; margin-top:0;">
                                                    Open New Ticket</h2>

                                                <div class="form-group">
                                                    <label>Title</label>
                                                    <asp:TextBox ID="txtNewTitle" runat="server" CssClass="form-control"
                                                        MaxLength="100" placeholder="Brief summary of the issue...">
                                                    </asp:TextBox>
                                                    <asp:RequiredFieldValidator runat="server"
                                                        ControlToValidate="txtNewTitle" ErrorMessage="Title is required"
                                                        ForeColor="Red" Display="Dynamic"
                                                        ValidationGroup="SubmitTicket"></asp:RequiredFieldValidator>
                                                </div>

                                                <div class="form-group">
                                                    <label>Description (Max 500 characters, ~100 words)</label>
                                                    <asp:TextBox ID="txtNewDesc" runat="server" TextMode="MultiLine"
                                                        Rows="5" CssClass="form-control"
                                                        placeholder="Detail the problem you are facing..."
                                                        onkeyup="checkCharLength(this, 500, 'lblDescCounter')">
                                                    </asp:TextBox>
                                                    <span id="lblDescCounter" class="char-counter">0/500 chars</span>
                                                    <asp:RequiredFieldValidator runat="server"
                                                        ControlToValidate="txtNewDesc"
                                                        ErrorMessage="Description is required" ForeColor="Red"
                                                        Display="Dynamic" ValidationGroup="SubmitTicket">
                                                    </asp:RequiredFieldValidator>
                                                </div>

                                                <asp:Button ID="btnSubmitTicket" runat="server" Text="Submit to Admin"
                                                    CssClass="btn" ValidationGroup="SubmitTicket"
                                                    OnClick="btnSubmitTicket_Click" />
                                            </div>

                                            <%-- History Grid --%>
                                                <div class="panel-box" style="flex: 2; min-width: 400px;">
                                                    <h2
                                                        style="font-family:'Space Mono',monospace; font-size:1.2rem; margin-top:0;">
                                                        My Support Tickets</h2>

                                                    <asp:GridView ID="gvMyReports" runat="server" CssClass="table"
                                                        AutoGenerateColumns="false" GridLines="None"
                                                        EmptyDataText="You haven't submitted any reports yet.">
                                                        <Columns>
                                                            <asp:TemplateField HeaderText="ID" ItemStyle-Width="120px"
                                                                ItemStyle-VerticalAlign="Top">
                                                                <ItemTemplate>
                                                                    <span
                                                                        style="font-family:'Space Mono',monospace; font-size:0.78rem; color:#374151; font-weight:700;">
                                                                        <%# Eval("TicketCode") %>
                                                                    </span>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>

                                                            <asp:TemplateField HeaderText="Issue Details"
                                                                ItemStyle-HorizontalAlign="Left"
                                                                ItemStyle-VerticalAlign="Top">
                                                                <ItemTemplate>
                                                                    <strong style="color:var(--primary);">
                                                                        <%# Eval("Title") %>
                                                                    </strong>
                                                                    <div class="desc-box">
                                                                        <%# Eval("Description") %>
                                                                    </div>
                                                                    <small
                                                                        style="color:#6b7280; font-family:'Space Mono',monospace; display:block; margin-top:4px;">
                                                                        <%# Eval("CreatedAt", "{0:dd MMM yyyy, HH:mm}" )
                                                                            %>
                                                                    </small>

                                                                    <%-- Show feedback if it's solved and exists --%>
                                                                        <asp:Panel runat="server"
                                                                            Visible='<%# Eval("AdminFeedback") != DBNull.Value && Eval("AdminFeedback").ToString().Trim() != "" %>'>
                                                                            <div class="feedback-box">
                                                                                <strong>Admin Feedback:</strong>
                                                                                <br />
                                                                                <%# Eval("AdminFeedback") %>
                                                                            </div>
                                                                        </asp:Panel>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>

                                                            <asp:TemplateField HeaderText="Status"
                                                                ItemStyle-Width="120px" ItemStyle-VerticalAlign="Top">
                                                                <ItemTemplate>
                                                                    <%# GetStatusBadge(Eval("Status").ToString()) %>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>

                                                        </Columns>
                                                    </asp:GridView>

                                                </div>

                                    </div>
                                </asp:Panel>

    </asp:Content>