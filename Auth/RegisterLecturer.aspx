<%@ Page Title="Register as Lecturer" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="RegisterLecturer.aspx.cs" Inherits="NoodleLearningSystem.RegisterLecturer" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet" />
        <style>
            main {
                max-width: 100% !important;
                margin: 0 !important;
                padding: 0 !important;
            }
        </style>
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div class="auth-page-wrap">
            <div class="auth-outer">
                <div class="auth-split-wrapper">

                    <!-- LEFT PANEL -->
                    <div class="auth-left-panel">
                        <div class="auth-panel-content">
                            <div class="auth-panel-logo">
                                <img src="/Images/noodle-logo.png" alt="Noodle" />
                            </div>
                            <h1 class="auth-panel-title">Teach &amp;<br />inspire<br />others!</h1>
                            <p class="auth-panel-subtitle">Join our team of expert instructors and share your knowledge
                                with eager learners on Noodle.</p>
                        </div>
                        <div class="auth-panel-decor">
                            <div class="auth-decor-shapes">
                                <div class="shape-circle"></div>
                                <div class="shape-rect">
                                    <span class="material-icons">cast_for_education</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- RIGHT FORM PANEL -->
                    <div class="auth-right-panel">
                        <div class="auth-form-header">
                            <h2 class="auth-form-title">Instructor Registration</h2>
                            <p class="auth-form-subtitle">Create your lecturer account — pending admin approval.</p>
                        </div>

                        <div class="form-group">
                            <label>Full Name</label>
                            <asp:TextBox ID="txtName" runat="server" CssClass="form-control-modern"
                                placeholder="Jane Lecturer"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName"
                                ErrorMessage="Full name is required" ForeColor="#e53e3e" Display="Dynamic"
                                Font-Size="0.82em">
                            </asp:RequiredFieldValidator>
                        </div>

                        <div class="form-group">
                            <label>Email Address</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control-modern" TextMode="Email"
                                placeholder="lecturer@example.com"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                                ErrorMessage="Email is required" ForeColor="#e53e3e" Display="Dynamic"
                                Font-Size="0.82em">
                            </asp:RequiredFieldValidator>
                            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                ValidationExpression="\w+([-+.']\w+)*@\w+([-.']\w+)*\.\w+([-.']\w+)*"
                                ErrorMessage="Invalid email format" ForeColor="#e53e3e" Display="Dynamic"
                                Font-Size="0.82em">
                            </asp:RegularExpressionValidator>
                        </div>

                        <div class="form-group">
                            <label>Phone Number</label>
                            <div class="phone-container">
                                <asp:DropDownList ID="ddlCountryCode" runat="server" CssClass="form-control-modern">
                                    <asp:ListItem Value="+60" Selected="True">+60</asp:ListItem>
                                    <asp:ListItem Value="+65">+65</asp:ListItem>
                                    <asp:ListItem Value="+1">+1</asp:ListItem>
                                    <asp:ListItem Value="+44">+44</asp:ListItem>
                                    <asp:ListItem Value="+86">+86</asp:ListItem>
                                    <asp:ListItem Value="+91">+91</asp:ListItem>
                                    <asp:ListItem Value="+61">+61</asp:ListItem>
                                </asp:DropDownList>
                                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control-modern"
                                    placeholder="123456789"></asp:TextBox>
                            </div>
                            <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone"
                                ErrorMessage="Phone required" ForeColor="#e53e3e" Display="Dynamic" Font-Size="0.82em">
                            </asp:RequiredFieldValidator>
                            <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone"
                                ValidationExpression="^\d{7,15}$" ErrorMessage="Digits only (7-15)" ForeColor="#e53e3e"
                                Display="Dynamic" Font-Size="0.82em"></asp:RegularExpressionValidator>
                        </div>

                        <div class="form-group">
                            <label>Date of Birth</label>
                            <div class="dob-container">
                                <asp:DropDownList ID="ddlDay" runat="server"></asp:DropDownList>
                                <asp:DropDownList ID="ddlMonth" runat="server"></asp:DropDownList>
                                <asp:DropDownList ID="ddlYear" runat="server"></asp:DropDownList>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Password</label>
                            <asp:TextBox ID="txtPass" runat="server" CssClass="form-control-modern" TextMode="Password"
                                placeholder="Minimum 6 characters"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPass"
                                ErrorMessage="Password required" ForeColor="#e53e3e" Display="Dynamic"
                                Font-Size="0.82em">
                            </asp:RequiredFieldValidator>
                            <div class="password-requirements">
                                <small>At least 6 characters, mix of letters &amp; numbers recommended.</small>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Confirm Password</label>
                            <asp:TextBox ID="txtConfirm" runat="server" CssClass="form-control-modern"
                                TextMode="Password" placeholder="Re-enter password"></asp:TextBox>
                            <asp:CompareValidator ID="cvPass" runat="server" ControlToValidate="txtConfirm"
                                ControlToCompare="txtPass" ErrorMessage="Passwords do not match" ForeColor="#e53e3e"
                                Display="Dynamic" Font-Size="0.82em"></asp:CompareValidator>
                        </div>

                        <div class="form-group">
                            <asp:Label ID="lblMsg" runat="server" ForeColor="#e53e3e"></asp:Label>
                        </div>

                        <asp:Button ID="btnRegister" runat="server" Text="Create Account" CssClass="btn-modern"
                            OnClick="btnRegister_Click" />

                        <div class="auth-links">
                            <p>Already have an account? <a href="Login.aspx">Sign In</a></p>
                            <p style="margin-top:8px;">Are you a student? <a href="Register.aspx">Register as
                                    Student</a></p>
                        </div>

                    </div>
                </div>
            </div>
        </div>
    </asp:Content>