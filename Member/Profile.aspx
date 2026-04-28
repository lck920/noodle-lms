<%@ Page Title="Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Profile.aspx.cs" Inherits="NoodleLearningSystem.Member.Profile" %>
    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div style="max-width:620px; margin:0 auto;">
            <div class="page-header">
                <h1>My Profile</h1>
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
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Phone Number</label>
                    <div class="phone-container">
                        <asp:DropDownList ID="ddlCountryCode" runat="server" CssClass="form-control">
                            <asp:ListItem Value="+60" Selected="True">+60</asp:ListItem>
                            <asp:ListItem Value="+65">+65</asp:ListItem>
                            <asp:ListItem Value="+1">+1</asp:ListItem>
                            <asp:ListItem Value="+44">+44</asp:ListItem>
                            <asp:ListItem Value="+86">+86</asp:ListItem>
                            <asp:ListItem Value="+91">+91</asp:ListItem>
                            <asp:ListItem Value="+61">+61</asp:ListItem>
                        </asp:DropDownList>
                        <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control"></asp:TextBox>
                    </div>
                </div>

                <div class="form-group">
                    <label>Date of Birth</label>
                    <div class="dob-container">
                        <asp:DropDownList ID="ddlDay" runat="server" CssClass="form-control"></asp:DropDownList>
                        <asp:DropDownList ID="ddlMonth" runat="server" CssClass="form-control"></asp:DropDownList>
                        <asp:DropDownList ID="ddlYear" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                </div>

                <div style="border-top:2px solid #e5e7eb; padding-top:20px; margin-top:8px;">
                    <div class="form-group">
                        <label style="color:var(--danger);">Confirm Password to Save Changes</label>
                        <asp:TextBox ID="txtConfirmPass" runat="server" CssClass="form-control" TextMode="Password"
                            placeholder="Enter current password"></asp:TextBox>
                    </div>
                </div>

                <asp:Button ID="btnSave" runat="server" Text="Update Profile" CssClass="btn btn-primary"
                    OnClick="btnSave_Click" />
            </div>

        </div>
    </asp:Content>