<%@ Page Title="Lecturer Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Profile.aspx.cs" Inherits="NoodleLearningSystem.Lecturer.Profile" %>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div style="max-width:540px; margin:0 auto;">
            <div class="page-header">
                <h1>Lecturer Profile</h1>
            </div>
            <div class="panel-box">
                <div class="form-group">
                    <label>Full Name <span
                            style="font-family:'Inter',sans-serif; font-weight:400; text-transform:none; font-size:0.8rem; color:#9ca3af;">(cannot
                            change)</span></label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" ReadOnly="true"
                        style="background:#f3f4f6; cursor:not-allowed;"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>Email <span
                            style="font-family:'Inter',sans-serif; font-weight:400; text-transform:none; font-size:0.8rem; color:#9ca3af;">(cannot
                            change)</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true"
                        style="background:#f3f4f6; cursor:not-allowed;"></asp:TextBox>
                </div>

                <div class="password-section"
                    style="border-top: 2px solid #e5e7eb; padding-top: 20px; margin-top: 24px;">
                    <h3 style="font-size: 1.1rem; margin-top: 0; margin-bottom: 16px;">Change Password</h3>

                    <div class="form-group">
                        <label>Current Password <span style="color:var(--danger);">*Required to save
                                changes</span></label>
                        <asp:TextBox ID="txtCurrentPass" runat="server" CssClass="form-control" TextMode="Password">
                        </asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label>New Password</label>
                        <asp:TextBox ID="txtNewPass" runat="server" CssClass="form-control" TextMode="Password">
                        </asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label>Confirm New Password</label>
                        <asp:TextBox ID="txtConfirmNewPass" runat="server" CssClass="form-control" TextMode="Password">
                        </asp:TextBox>
                    </div>
                </div>

                <asp:Button ID="btnSave" runat="server" Text="Update Password" CssClass="btn btn-primary"
                    OnClick="btnSave_Click" />

                <asp:Label ID="lblMsg" runat="server" ForeColor="Green"
                    style="display:block; margin-top:14px; font-family:'Space Mono',monospace; font-size:0.84rem;">
                </asp:Label>
            </div>
        </div>

    </asp:Content>