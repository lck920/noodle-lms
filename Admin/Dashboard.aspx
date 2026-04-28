<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="NoodleLearningSystem.Admin.Dashboard" %>
    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <!-- Page Header -->
        <div class="page-header">
            <h1>Admin Dashboard</h1>
        </div>

        <!-- Stats -->
        <div class="stats-container">
            <div class="stat-card">
                <div class="stat-number">
                    <asp:Label ID="lblUsers" runat="server" Text="0"></asp:Label>
                </div>
                <div class="stat-label">Total Students</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">
                    <asp:Label ID="lblLecturers" runat="server" Text="0"></asp:Label>
                </div>
                <div class="stat-label">Lecturers</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">
                    <asp:Label ID="lblCourses" runat="server" Text="0"></asp:Label>
                </div>
                <div class="stat-label">Total Courses</div>
            </div>
            <div class="stat-card">
                <div class="stat-number" style="color: var(--tertiary);">
                    <asp:Label ID="lblPending" runat="server" Text="0"></asp:Label>
                </div>
                <div class="stat-label">Pending Reviews</div>
            </div>
        </div>

        <!-- Review Table -->
        <div class="panel-box">
            <h2>Pending Course Reviews</h2>
            <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="alert alert-danger"></asp:Label>

            <asp:GridView ID="gvPending" runat="server" AutoGenerateColumns="False" CssClass="table" GridLines="None"
                EmptyDataText="No courses pending review." OnRowCommand="gvPending_RowCommand">
                <Columns>
                    <asp:ImageField DataImageUrlField="ThumbnailPath" HeaderText="Image" ControlStyle-Width="60px"
                        ControlStyle-Height="40px" ControlStyle-CssClass="rounded">
                    </asp:ImageField>
                    <asp:BoundField DataField="Title" HeaderText="Course Title" />
                    <asp:BoundField DataField="Level" HeaderText="Level" />
                    <asp:BoundField DataField="LecturerName" HeaderText="Lecturer" />
                    <asp:BoundField DataField="CreatedDate" HeaderText="Submitted On"
                        DataFormatString="{0:MMM dd, yyyy}" />
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <asp:LinkButton ID="btnApprove" runat="server" CommandName="Approve"
                                CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-success"
                                Text="Accept"
                                OnClientClick="return confirm('Approve this course? It will become visible to users.');">
                            </asp:LinkButton>
                            &nbsp;
                            <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject"
                                CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-danger" Text="Reject"
                                OnClientClick="return confirm('Reject this course?');">
                            </asp:LinkButton>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

    </asp:Content>