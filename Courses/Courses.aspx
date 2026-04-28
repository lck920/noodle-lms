<%@ Page Title="Courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Courses.aspx.cs" Inherits="NoodleLearningSystem.Courses" %>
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

            .grayscale-img {
                filter: grayscale(100%) opacity(0.7);
            }

            .page-hero {
                background: var(--dark);
                background-image: radial-gradient(circle, rgba(255, 255, 255, 0.06) 1px, transparent 1px);
                background-size: 20px 20px;
                color: #fff;
                padding: 36px 30px;
                border-radius: 14px;
                border: 2px solid #000;
                box-shadow: 6px 6px 0px 0px rgba(0, 0, 0, 1);
                margin-bottom: 28px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                flex-wrap: wrap;
                gap: 16px;
            }

            .page-hero h1 {
                margin: 0;
                font-size: 1.8rem;
                color: #fff;
            }

            .page-hero p {
                margin: 6px 0 0;
                opacity: 0.7;
                font-size: 0.92rem;
            }
        </style>
    </asp:Content>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <div class="page-hero">
            <div>
                <h1>All Courses</h1>
                <p>Explore our library of programming courses.</p>
            </div>
            <div class="search-bar" style="margin:0;">
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Search courses..."
                    style="max-width:240px; background:#1f2937; color:#fff; border-color:rgba(255,255,255,0.3);">
                </asp:TextBox>
                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn" OnClick="btnSearch_Click" />
            </div>
        </div>

        <div class="card-grid">
            <asp:Repeater ID="rptCourses" runat="server">
                <ItemTemplate>
                    <div class="card" style="position: relative;">
                        <img src='<%# Eval("ThumbnailPath") %>' alt='<%# Eval("Title") %>'
                            style="width:100%; height:150px; object-fit:cover; border-bottom:2px solid #000;" <%#
                            Eval("Status").ToString()=="Closed" ? "class=\" grayscale-img\"" : "" %> />

                        <%-- Block banner if closed --%>
                            <asp:Panel runat="server" Visible='<%# Eval("Status").ToString() == "Closed" %>'
                                style="position: absolute; top: 10px; left: 10px; background: #000; color: #fff; padding: 4px 10px; border-radius: 6px; font-family: 'Space Mono', monospace; font-size: 0.8rem; font-weight: bold; border: 2px solid #fff; box-shadow: 2px 2px 0 #000;">
                                COURSE CLOSED
                            </asp:Panel>
                            <div class="card-body">
                                <span class="badge-level">
                                    <%# Eval("Level") %>
                                </span>
                                <h3 class="card-title">
                                    <%# Eval("Title") %>
                                </h3>
                                <p class="truncate-text" style="font-size:0.88rem; color:#6b7280; margin-bottom:16px;">
                                    <%# Eval("Description").ToString().Length> 100 ?
                                        Eval("Description").ToString().Substring(0, 100) + "..." : Eval("Description")
                                        %>
                                </p>
                                <div style="display:flex; justify-content:space-between; align-items:center;">
                                    <%-- Normal Button if Accepted --%>
                                        <asp:HyperLink runat="server"
                                            NavigateUrl='<%# "CourseDetails.aspx?id=" + Eval("CourseId") %>'
                                            CssClass="btn" Visible='<%# Eval("Status").ToString() == "Accepted" %>'>
                                            View Details
                                        </asp:HyperLink>

                                        <%-- Locked Button if Closed (students can still view details but won't be able
                                            to enroll, so we just grey it out slightly, or we can just say View Details
                                            (Closed)) --%>
                                            <asp:HyperLink runat="server"
                                                NavigateUrl='<%# "CourseDetails.aspx?id=" + Eval("CourseId") %>'
                                                CssClass="btn btn-outline"
                                                style="color: #6b7280; border-color: #d1d5db;"
                                                Visible='<%# Eval("Status").ToString() == "Closed" %>'>
                                                View Details
                                            </asp:HyperLink>
                                            <small
                                                style="font-family:'Space Mono',monospace; font-size:0.72rem; color:#9ca3af; font-weight:700;">
                                                <%# Eval("StudentCount") %> Students
                                            </small>
                                </div>
                            </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

    </asp:Content>