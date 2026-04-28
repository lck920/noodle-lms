<%@ Page Title="Manage Courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ManageCourses.aspx.cs" Inherits="NoodleLearningSystem.Lecturer.ManageCourses" %>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div class="page-header">
            <h1>Manage Courses</h1>
        </div>

        <!-- Course Editor Panel -->
        <div class="panel-box" style="margin-bottom:28px;">
            <asp:Panel ID="pnlEditor" runat="server">
                <asp:HiddenField ID="hfCourseId" runat="server" />

                <div class="form-group">
                    <label>Course Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle"
                        ErrorMessage="Title is required" ForeColor="#e53e3e" ValidationGroup="Editor"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label>Description</label>
                    <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4">
                    </asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="txtDesc"
                        ErrorMessage="Description is required" ForeColor="#e53e3e" ValidationGroup="Editor"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label>Level</label>
                    <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-control">
                        <asp:ListItem>Beginner</asp:ListItem>
                        <asp:ListItem>Intermediate</asp:ListItem>
                        <asp:ListItem>Advanced</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div class="form-group">
                    <label>Course Thumbnail Image</label>
                    <div style="margin-bottom:10px;">
                        <asp:Image ID="imgPreview" runat="server" Height="100px" Visible="false"
                            style="border:2px solid #000; border-radius:8px; box-shadow:2px 2px 0 #000;" />
                        <asp:CheckBox ID="chkRemoveImage" runat="server" Text=" Remove current image" Visible="false" />
                    </div>
                    <asp:FileUpload ID="fuThumbnail" runat="server" CssClass="form-control" />
                    <small
                        style="font-family:'Space Mono',monospace; font-size:0.72rem; color:#9ca3af; margin-top:5px; display:block;">
                        JPG, PNG, GIF · Max 5MB · Leave empty to keep current
                    </small>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblMsg" runat="server" EnableViewState="false"></asp:Label>
                </div>

                <div style="display:flex; gap:10px;">
                    <asp:Button ID="btnSave" runat="server" Text="Save Course" CssClass="btn btn-success"
                        OnClick="btnSave_Click" ValidationGroup="Editor" />
                    <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn" OnClick="btnCancel_Click"
                        Visible="false" />
                </div>
            </asp:Panel>
        </div>

        <!-- Courses Table -->
        <div class="panel-box">
            <h3>My Courses</h3>
            <asp:GridView ID="gvCourses" runat="server" CssClass="table" AutoGenerateColumns="False"
                DataKeyNames="CourseId" OnRowCommand="gvCourses_RowCommand" OnRowDeleting="gvCourses_RowDeleting">
                <Columns>
                    <asp:BoundField DataField="CourseId" HeaderText="ID" ReadOnly="True" />

                    <asp:TemplateField HeaderText="Course">
                        <ItemTemplate>
                            <div style="display:flex; align-items:center; gap:10px;">
                                <asp:Image ID="imgThumb" runat="server"
                                    ImageUrl='<%# Eval("ThumbnailPath") != DBNull.Value ? Eval("ThumbnailPath") : "~/Images/default-course.png" %>'
                                    Width="50" Height="50"
                                    style="object-fit:cover; border:2px solid #000; border-radius:6px;" />
                                <div>
                                    <strong style="font-family:'Space Mono',monospace; font-size:0.88rem;">
                                        <%# Eval("Title") %>
                                    </strong><br />
                                    <span class="badge-level">
                                        <%# Eval("Level") %>
                                    </span>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <%# GetStatusBadge(Eval("Status")) %>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Analytics" ItemStyle-HorizontalAlign="Center">
                        <ItemTemplate>
                            <div style="font-family:'Space Mono',monospace; font-size:0.75rem; line-height:1.8;">
                                <span style="color:#6b7280;">Enrolled:</span> <strong>
                                    <%# Eval("EnrollmentCount") %>
                                </strong><br />
                                <span style="color:#6b7280;">Completed:</span> <strong>
                                    <%# Eval("CompletionCount") %>
                                </strong>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <div style="display:flex; gap:6px; flex-wrap:wrap;">
                                <asp:LinkButton ID="btnView" runat="server" CommandName="ViewDetails"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-info"
                                    Text="View">
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditCourse"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-primary"
                                    Text="Edit" Visible='<%# Eval("Status").ToString() == "Draft" %>'>
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnContent" runat="server" CommandName="ManageContent"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-success"
                                    Text="Content" Visible='<%# Eval("Status").ToString() == "Accepted" %>'
                                    CausesValidation="false">
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnSubmit" runat="server" CommandName="SubmitReview"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm" Text="Submit"
                                    Visible='<%# Eval("Status").ToString() == "Draft" %>'
                                    style="background:var(--tertiary); border-color:#000; color:#000;"
                                    OnClientClick="return confirm('Submit for review? You cannot edit info while pending.');">
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-danger"
                                    Text="Del" Visible='<%# Eval("Status").ToString() == "Draft" %>'
                                    OnClientClick="return confirm('Are you sure you want to delete this course?');">
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnClose" runat="server" CommandName="CloseCourse"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-outline"
                                    style="border-color:#e74c3c; color:#e74c3c;" Text="Close"
                                    Visible='<%# Eval("Status").ToString() == "Accepted" %>'
                                    OnClientClick="return confirm('Close this course? Students will no longer be able to enroll or access its contents.');">
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnOpen" runat="server" CommandName="OpenCourse"
                                    CommandArgument='<%# Eval("CourseId") %>' CssClass="btn btn-sm btn-outline"
                                    style="border-color:#2ecc71; color:#2ecc71;" Text="Reopen"
                                    Visible='<%# Eval("Status").ToString() == "Closed" %>'
                                    OnClientClick="return confirm('Reopen this course? It will be available for enrollment again.');">
                                </asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
                <EmptyDataTemplate>
                    <div style="padding:24px; text-align:center; font-family:'Space Mono',monospace; color:#9ca3af;">
                        No courses yet. Start by creating one above!
                    </div>
                </EmptyDataTemplate>
            </asp:GridView>
        </div>

    </asp:Content>