<%@ Page Title="Course Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CourseDetails.aspx.cs" Inherits="NoodleLearningSystem.CourseDetails" %>
    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .lessons-scroll {
                max-height: 340px;
                overflow-y: auto;
                border: 2px solid #e5e7eb;
                border-radius: 8px;
                padding: 8px;
                background: #f9fafb;
            }

            .lessons-scroll::-webkit-scrollbar {
                width: 6px;
            }

            .lessons-scroll::-webkit-scrollbar-track {
                background: #f1f1f1;
                border-radius: 4px;
            }

            .lessons-scroll::-webkit-scrollbar-thumb {
                background: #d1d5db;
                border-radius: 4px;
            }
        </style>
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div class="course-detail-card">
            <% if (IsClosed) { %>
                <div
                    style="background: #fee2e2; border-left: 4px solid #ef4444; padding: 16px; margin-bottom: 24px; border-radius: 4px; display: flex; align-items: center; gap: 12px;">
                    <span style="font-size: 1.5rem;">🔒</span>
                    <div>
                        <strong style="color: #991b1b; display: block; font-family: 'Space Mono', monospace;">Course
                            Closed</strong>
                        <span style="color: #b91c1c; font-size: 0.9rem;">The lecturer has closed this course. New
                            students can no longer enroll.</span>
                    </div>
                </div>
                <% } %>

                    <h1 runat="server" id="hTitle" style="margin-top:0;"></h1>
                    <p><span id="spDesc" runat="server" style="color:#4b5563; font-size:1rem; line-height:1.6;"></span>
                    </p>
                    <p>
                        <span
                            style="font-family:'Space Mono',monospace; font-size:0.8rem; font-weight:700; text-transform:uppercase; letter-spacing:0.05em; color:#6b7280;">Level:</span>
                        <span runat="server" id="spLevel"
                            style="font-family:'Space Mono',monospace; font-weight:700; margin-left:6px;"></span>
                    </p>

                    <div style="display:flex; gap:10px; flex-wrap:wrap; margin-top:20px;">
                        <% if (Session["UserId"] !=null) { %>
                            <asp:Button ID="btnEnroll" runat="server" Text="Enroll Now" CssClass="btn btn-primary"
                                OnClick="btnEnroll_Click" />
                            <asp:Button ID="btnManageContent" runat="server" Text="Manage Content"
                                CssClass="btn btn-info" Visible="false" OnClick="btnManageContent_Click" />
                            <% } else { %>
                                <a href="/Auth/Login.aspx" class="btn btn-primary">Login to Enroll</a>
                                <% } %>
                    </div>
        </div>

        <div class="panel-box">
            <h3 style="font-family:'Space Mono',monospace; margin-top:0; font-size:1rem;">
                Lessons Preview
            </h3>
            <div class="lessons-scroll">
                <asp:Repeater ID="rptLessons" runat="server">
                    <ItemTemplate>
                        <div class="lesson-item">
                            <div>
                                <span class="lesson-badge">L<%# Eval("OrderNo") %></span>
                                <span style="font-weight:600; color:#1f2937;">
                                    <%# Eval("Title") %>
                                </span>
                            </div>
                            <div>
                                <asp:PlaceHolder runat="server" Visible='<%# IsEnrolled %>'>
                                    <a href='<%# ResolveUrl("~/Member/LessonView.aspx?courseId=" + Request.QueryString["id"] + "&moduleId=" + Eval("ModuleId")) %>'
                                        class="btn btn-sm btn-success">Start</a>
                                </asp:PlaceHolder>
                                <asp:PlaceHolder runat="server" Visible='<%# !IsEnrolled %>'>
                                    <span
                                        style="font-family:'Space Mono',monospace; font-size:0.72rem; color:#9ca3af; font-weight:700; text-transform:uppercase; letter-spacing:0.05em;">Locked</span>
                                </asp:PlaceHolder>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

    </asp:Content>