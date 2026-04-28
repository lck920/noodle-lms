<%@ Page Title="My Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="NoodleLearningSystem.Member.Dashboard" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .truncate-text {
                display: -webkit-box;
                -webkit-line-clamp: 2;
                line-clamp: 2;
                -webkit-box-orient: vertical;
                overflow: hidden;
            }

            .progress-label {
                display: flex;
                justify-content: space-between;
                font-family: 'Space Mono', monospace;
                font-size: 0.72rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: #9ca3af;
                margin-bottom: 5px;
            }

            .progress-pct {
                color: var(--primary);
            }

            .progress-track {
                background: #e5e7eb;
                border-radius: 4px;
                height: 8px;
                overflow: hidden;
                border: 1.5px solid #000;
            }

            .progress-fill {
                background: var(--primary);
                height: 100%;
                border-radius: 2px;
                transition: width 0.4s ease;
            }

            .continue-btn {
                display: block;
                text-align: center;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div class="page-header">
            <div>
                <h1>My Dashboard</h1>
                <p style="margin: 4px 0 0; color: #6b7280; font-size: 0.9rem;">
                    Track your enrolled courses and progress.
                </p>
            </div>
            <a href="../Courses/Courses.aspx" class="btn">Browse More Courses</a>
        </div>

        <div class="card-grid">
            <asp:Repeater ID="rptMyCourses" runat="server">
                <ItemTemplate>

                    <div class="card">
                        <img src='<%# ResolveUrl(Eval("ThumbnailPath").ToString()) %>' alt="Course Thumbnail"
                            style="width: 100%; height: 150px; object-fit: cover; border-bottom: 2px solid #000;" />

                        <div class="card-body">
                            <h3 class="card-title">
                                <%# Eval("Title") %>
                            </h3>

                            <%-- Progress Bar --%>
                                <div style="margin-bottom: 16px;">
                                    <div class="progress-label">
                                        <span>Progress</span>
                                        <span class="progress-pct">
                                            <%# GetProgress(Eval("CompletedModules"), Eval("TotalModules")) %>%
                                        </span>
                                    </div>
                                    <div class="progress-track">
                                        <div class="progress-fill"
                                            data-progress='<%# GetProgress(Eval("CompletedModules"), Eval("TotalModules")) %>'>
                                        </div>
                                    </div>
                                </div>

                                <a href='<%# ResolveUrl("LessonView.aspx?courseId=" + Eval("CourseId")) %>'
                                    class="btn btn-primary continue-btn">
                                    Continue Learning
                                </a>
                        </div>
                    </div>

                </ItemTemplate>
            </asp:Repeater>

            <asp:Label ID="lblNone" runat="server" Visible="false" Text="You are not enrolled in any courses yet."
                style="font-family: 'Space Mono', monospace; color: #9ca3af;">
            </asp:Label>
        </div>

        <script>
            document.querySelectorAll('.progress-fill').forEach(function (el) {
                el.style.width = (el.getAttribute('data-progress') || '0') + '%';
            });
        </script>

    </asp:Content>