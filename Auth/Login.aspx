<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="NoodleLearningSystem.Login" %>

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
                            <h1 class="auth-panel-title">Welcome<br />back!</h1>
                            <p class="auth-panel-subtitle">Sign in to continue your learning journey with Noodle
                                Learning System.</p>
                        </div>
                        <div class="auth-panel-decor">
                            <div class="auth-decor-shapes">
                                <div class="shape-circle"></div>
                                <div class="shape-rect">
                                    <span class="material-icons">school</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- RIGHT FORM PANEL -->
                    <div class="auth-right-panel">
                        <div class="auth-form-header">
                            <h2 class="auth-form-title">Sign In</h2>
                            <p class="auth-form-subtitle">Enter your details to access your account.</p>
                        </div>

                        <asp:Panel ID="pnlLogin" runat="server" DefaultButton="btnLogin">

                            <div class="form-group">
                                <label>Email Address</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control-modern"
                                    TextMode="Email" placeholder="name@example.com"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                                    ErrorMessage="Email is required" ForeColor="#e53e3e" Display="Dynamic"
                                    Font-Size="0.82em">
                                </asp:RequiredFieldValidator>
                            </div>

                            <div class="form-group">
                                <label>Password</label>
                                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control-modern"
                                    TextMode="Password" placeholder="Enter your password">
                                </asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword"
                                    ErrorMessage="Password is required" ForeColor="#e53e3e" Display="Dynamic"
                                    Font-Size="0.82em">
                                </asp:RequiredFieldValidator>
                            </div>

                            <div class="form-group">
                                <label>Login as:</label>
                                <!-- Visible toggle buttons for UX -->
                                <div class="role-btn-group">
                                    <button type="button" class="role-btn active"
                                        onclick="selectRole('Member', this)">Student</button>
                                    <button type="button" class="role-btn"
                                        onclick="selectRole('Lecturer', this)">Lecturer</button>
                                    <button type="button" class="role-btn"
                                        onclick="selectRole('Admin', this)">Admin</button>
                                </div>
                                <!-- Hidden RadioButtonList keeps the ASP.NET postback value -->
                                <div style="display:none;">
                                    <asp:RadioButtonList ID="rblRole" runat="server" RepeatDirection="Horizontal">
                                        <asp:ListItem Value="Member" Selected="True">Student</asp:ListItem>
                                        <asp:ListItem Value="Lecturer">Lecturer</asp:ListItem>
                                        <asp:ListItem Value="Admin">Admin</asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>

                            <div class="form-group">
                                <asp:Label ID="lblMessage" runat="server" ForeColor="#e53e3e"></asp:Label>
                            </div>

                            <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn-modern"
                                OnClick="btnLogin_Click" />

                            <div class="auth-links">
                                <p>Don't have an account?</p>
                                <p>
                                    <a href="Register.aspx">Student Registration</a>
                                    &nbsp;|&nbsp;
                                    <a href="RegisterLecturer.aspx">Lecturer Registration</a>
                                </p>
                            </div>

                        </asp:Panel>
                    </div>

                </div>
            </div>
        </div>

        <script>
            function selectRole(value, btn) {
                // Update visual buttons
                document.querySelectorAll('.role-btn').forEach(function (b) {
                    b.classList.remove('active');
                });
                btn.classList.add('active');

                // Sync the hidden RadioButtonList so code-behind still works
                var rbl = document.getElementById('<%= rblRole.ClientID %>');
                if (rbl) {
                    var radios = rbl.querySelectorAll('input[type="radio"]');
                    radios.forEach(function (r) {
                        r.checked = (r.value === value);
                    });
                }
            }
        </script>
    </asp:Content>