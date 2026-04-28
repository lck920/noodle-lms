<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs"
    Inherits="NoodleLearningSystem.Default" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .truncate-text {
                display: -webkit-box;
                -webkit-line-clamp: 3;
                line-clamp: 3;
                -webkit-box-orient: vertical;
                overflow: hidden;
                text-overflow: ellipsis;
            }

            .section-title {
                font-family: 'Space Mono', monospace;
                font-size: 1.5rem;
                font-weight: 700;
                margin-bottom: 20px;
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .section-title::after {
                content: '';
                flex: 1;
                height: 2px;
                background: #000;
            }
        </style>
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <!-- Dashboard Section -->
        <div class="dashboard-header" style="margin-bottom: 30px;">
            <% if (Session["UserId"] !=null) { %>
                <h1 style="font-family: 'Space Mono', monospace; font-size: 2rem; margin-bottom: 8px;">Dashboard</h1>
                <p style="color: #6b7280; font-size: 1rem; margin-top: 0;">Overview of learning performance and metrics.
                </p>
                <% } %>
                    <% if (Session["UserId"]==null) { %>
                        <div class="hero">
                            <h1>Welcome to Noodle</h1>
                            <p>Master programming with our interactive courses and virtual lab.</p>
                            <a href="/Auth/Register.aspx" class="btn">Get Started</a>
                        </div>
                        <% } %>
        </div>

        <% if (Session["UserId"] !=null) { %>
            <!-- Stats Row -->
            <div class="stats-container">
                <div class="stat-card" style="border-right-width: 4px; border-bottom-width: 4px;">
                    <div class="stat-number">24</div>
                    <div class="stat-label">Enrolled Courses</div>
                </div>
                <div class="stat-card" style="border-right-width: 4px; border-bottom-width: 4px;">
                    <div class="stat-number" style="color: var(--success);">12</div>
                    <div class="stat-label">Completed</div>
                </div>
                <div class="stat-card" style="border-right-width: 4px; border-bottom-width: 4px;">
                    <div class="stat-number" style="color: var(--tertiary);">85%</div>
                    <div class="stat-label">Average Score</div>
                </div>
                <div class="stat-card" style="border-right-width: 4px; border-bottom-width: 4px;">
                    <div class="stat-number" style="color: var(--secondary);">120h</div>
                    <div class="stat-label">Time Learned</div>
                </div>
            </div>

            <!-- Performance Chart Placeholder -->
            <div class="chart-container"
                style="background:var(--white); border:2px solid var(--border); border-right-width: 4px; border-bottom-width: 4px; border-radius:12px; padding:24px; margin-bottom:40px; box-shadow: var(--shadow);">
                <h3
                    style="margin-top:0; font-family:'Space Mono', monospace; font-size:1.2rem; margin-bottom: 24px; display: flex; align-items: center; justify-content: space-between;">
                    Learning Activity
                    <span class="badge-level" style="background: var(--primary);">Weekly</span>
                </h3>

                <div
                    style="display:flex; align-items:flex-end; justify-content: space-around; height:220px; padding-bottom:10px; border-bottom:2px solid var(--border);">
                    <!-- Chart Bars -->
                    <div
                        style="width: 8%; background:var(--primary); height:40%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--secondary); height:65%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--tertiary); height:30%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--success); height:90%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--primary); height:55%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--secondary); height:75%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                    <div
                        style="width: 8%; background:var(--tertiary); height:100%; border:2px solid var(--border); border-radius:6px 6px 0 0; transition: height 0.3s ease;">
                    </div>
                </div>

                <div
                    style="display:flex; justify-content:space-around; margin-top:12px; font-family:'Space Mono', monospace; font-size:0.85rem; color:#6b7280; font-weight:700; text-transform: uppercase;">
                    <span style="width: 8%; text-align: center;">Mon</span>
                    <span style="width: 8%; text-align: center;">Tue</span>
                    <span style="width: 8%; text-align: center;">Wed</span>
                    <span style="width: 8%; text-align: center;">Thu</span>
                    <span style="width: 8%; text-align: center;">Fri</span>
                    <span style="width: 8%; text-align: center;">Sat</span>
                    <span style="width: 8%; text-align: center;">Sun</span>
                </div>
            </div>
            <% } %>

                <!-- Featured Courses -->
                <div class="section-title">Featured Courses</div>
                <div class="card-grid">
                    <asp:Repeater ID="rptFeatured" runat="server">
                        <ItemTemplate>
                            <div class="card">
                                <img src='<%# Eval("ThumbnailPath") %>' alt='<%# Eval("Title") %>'
                                    style="width:100%; height:150px; object-fit:cover; border-bottom: 2px solid #000;" />
                                <div class="card-body">
                                    <span class="badge-level">
                                        <%# Eval("Level") %>
                                    </span>
                                    <h3 class="card-title">
                                        <%# Eval("Title") %>
                                    </h3>
                                    <p class="truncate-text"
                                        style="font-size:0.88rem; color:#6b7280; margin-bottom:16px;">
                                        <%# Eval("Description") %>
                                    </p>
                                    <a href='Courses/CourseDetails.aspx?id=<%# Eval("CourseId") %>' class="btn">View
                                        Details</a>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

    </asp:Content>