<%@ Page Title="Manage Courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ManageCourses.aspx.cs" Inherits="NoodleLearningSystem.Admin.ManageCourses" %>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <h1>Manage Courses</h1>
        <asp:Panel ID="pnlAdd" runat="server" GroupingText="Add New Course">
            <div class="form-group">
                <label>Title:</label>
                <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control"></asp:TextBox>
            </div>
            <div class="form-group">
                <label>Description:</label>
                <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine"></asp:TextBox>
            </div>
            <div class="form-group">
                <label>Level:</label>
                <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-control">
                    <asp:ListItem>Beginner</asp:ListItem>
                    <asp:ListItem>Intermediate</asp:ListItem>
                    <asp:ListItem>Advanced</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Course Thumbnail Image:</label>
                <asp:FileUpload ID="fuThumbnail" runat="server" CssClass="form-control" />
                <small class="form-text text-muted">Upload an image (JPG, PNG, GIF). Max 5MB.</small>
            </div>
            <asp:Button ID="btnAdd" runat="server" Text="Add Course" CssClass="btn btn-success"
                OnClick="btnAdd_Click" />
        </asp:Panel>
        <br />
        <asp:GridView ID="gvCourses" runat="server" CssClass="table" AutoGenerateColumns="False" DataKeyNames="CourseId"
            OnRowDeleting="gvCourses_RowDeleting" OnRowEditing="gvCourses_RowEditing"
            OnRowCancelingEdit="gvCourses_RowCancelingEdit" OnRowUpdating="gvCourses_RowUpdating">
            <Columns>
                <asp:BoundField DataField="CourseId" HeaderText="ID" ReadOnly="True" />
                <asp:BoundField DataField="Title" HeaderText="Title" />
                <asp:BoundField DataField="Level" HeaderText="Level" />
                <asp:CommandField ShowEditButton="True" ShowDeleteButton="True" />
            </Columns>
        </asp:GridView>
    </asp:Content>