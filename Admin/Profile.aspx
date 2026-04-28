<%@ Page Title="Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Profile.aspx.cs" Inherits="NoodleLearningSystem.Admin.Profile" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .password-section {
                border-top: 2px solid #e5e7eb;
                padding-top: 20px;
                margin-top: 24px;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div style="max-width:620px; margin:0 auto;">
            <div class="page-header">
                <h1>Admin Profile</h1>
            </div>

            <div class="panel-box">
                <asp:Label ID="lblMsg" runat="server" EnableViewState="false"
                    style="margin-bottom:16px; display:block; font-family:'Space Mono',monospace; font-size:0.85rem;">
                </asp:Label>

                <div class="form-group">
                    <label>Full Name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Email Address</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true"
                        style="background:#f3f4f6; cursor:not-allowed;"></asp:TextBox>
                </div>

                <div class="password-section">
                    <h3 style="font-size: 1.1rem; margin-top: 0; margin-bottom: 16px;">Change Password</h3>
                    <p style="font-size: 0.85rem; color: #6b7280; margin-bottom: 16px;">Leave blank if you do not want
                        to change your password.</p>

                    <div class="form-group">
                        <label>Current Password <span style="color:var(--danger);">*Required to save any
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

                <asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="btn btn-primary"
                    OnClick="btnSave_Click" />
            </div>
        </div>
    </asp:Content>