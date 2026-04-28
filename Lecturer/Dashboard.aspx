<%@ Page Title="Lecturer Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="NoodleLearningSystem.Lecturer.Dashboard" %>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div class="page-header">
            <div>
                <h1>Lecturer Dashboard</h1>
                <p style="margin:4px 0 0; color:#6b7280; font-size:0.9rem;">
                    Welcome back, <strong>
                        <%= Session["FullName"] %>
                    </strong>!
                </p>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="panel-box" style="margin-bottom:24px;">
            <h3>Quick Actions</h3>
            <div style="display:flex; gap:12px; flex-wrap:wrap;">
                <a href="ManageCourses.aspx" class="btn btn-primary">Manage Courses</a>
            </div>
        </div>

        <!-- My Courses Table -->
        <div class="panel-box">
            <h3>My Courses</h3>
            <asp:GridView ID="gvMyCourses" runat="server" CssClass="table" AutoGenerateColumns="False">
                <Columns>
                    <asp:BoundField DataField="CourseId" HeaderText="ID" />
                    <asp:BoundField DataField="Title" HeaderText="Course Title" />
                    <asp:BoundField DataField="Level" HeaderText="Level" />
                    <asp:BoundField DataField="EnrollmentCount" HeaderText="Students Enrolled" />
                </Columns>
            </asp:GridView>
        </div>

    </asp:Content>