<%@ Page Title="Manage Lessons" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ManageLessons.aspx.cs" Inherits="NoodleLearningSystem.Lecturer.ManageLessons" ValidateRequest="false" %>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <h1>Manage Lessons</h1>
        <asp:Panel ID="pnlAdd" runat="server" GroupingText="Add Lesson">
            <div class="form-group">
                <label>Course:</label>
                <asp:DropDownList ID="ddlCourse" runat="server" CssClass="form-control"></asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Title:</label>
                <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control"></asp:TextBox>
            </div>
            <div class="form-group">
                <label>Video URL (Embed):</label>
                <asp:TextBox ID="txtVid" runat="server" CssClass="form-control"></asp:TextBox>
            </div>
            <div class="form-group">
                <label>Content:</label>
                <asp:TextBox ID="txtContent" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="5">
                </asp:TextBox>
            </div>
            <div class="form-group">
                <label>Order No:</label>
                <asp:TextBox ID="txtOrder" runat="server" CssClass="form-control" TextMode="Number"></asp:TextBox>
            </div>
            <asp:Button ID="btnAdd" runat="server" Text="Add Lesson" CssClass="btn btn-success"
                OnClick="btnAdd_Click" />
        </asp:Panel>
        <br />
        <asp:GridView ID="gvLessons" runat="server" CssClass="table" AutoGenerateColumns="False" DataKeyNames="LessonId"
            OnRowDeleting="gvLessons_RowDeleting">
            <Columns>
                <asp:BoundField DataField="LessonId" HeaderText="ID" />
                <asp:BoundField DataField="CourseTitle" HeaderText="Course" />
                <asp:BoundField DataField="Title" HeaderText="Title" />
                <asp:BoundField DataField="OrderNo" HeaderText="Order" />
                <asp:CommandField ShowDeleteButton="True" />
            </Columns>
        </asp:GridView>
    </asp:Content>