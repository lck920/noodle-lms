<%@ Page Title="Lesson" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="LessonView.aspx.cs" Inherits="NoodleLearningSystem.Member.LessonView" %>
    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div style="display:flex; max-width: 1200px; margin: 0 auto; gap: 20px;">
            <!-- Sidebar -->
            <div
                style="width: 280px; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 6px rgba(0,0,0,0.05); height: fit-content;">
                <h3
                    style="margin-top:0; color:#2d3436; font-size:1.2rem; border-bottom: 2px solid #f1f2f6; padding-bottom: 10px;">
                    Course Content</h3>
                <asp:Repeater ID="rptList" runat="server">
                    <ItemTemplate>
                        <div style="padding: 10px 0; border-bottom: 1px solid #f1f2f6;">
                            <a href='LessonView.aspx?courseId=<%# Eval("CourseId") %>&moduleId=<%# Eval("ModuleId") %>'
                                style="text-decoration:none; color: #636e72; font-weight: 500; display:block; transition: color 0.2s;">
                                <span style="color:#a29bfe; font-weight:bold; margin-right:5px;">
                                    <%# Eval("OrderNo") %>.
                                </span>
                                <%# Eval("Title") %>
                            </a>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <!-- Content Area -->
            <div
                style="flex:1; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                <h1 id="hTitle" runat="server" style="margin-top:0; color:#2d3436; font-size: 2rem;">Select a Lesson
                </h1>

                <!-- Video Section -->
                <div id="divVideo" runat="server" visible="false"
                    style="margin: 20px 0; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.1);">
                    <iframe width="100%" height="450" frameborder="0" src="<%= VideoUrl %>" allowfullscreen></iframe>
                </div>

                <!-- Text Content -->
                <div id="divContent" runat="server"
                    style="margin-top: 20px; font-size: 1.1em; line-height: 1.6; color: #636e72;"></div>

                <!-- Quiz Section -->
                <asp:Panel ID="pnlQuiz" runat="server" Visible="false" CssClass="quiz-container">
                    <div
                        style="background: #f8f9fa; padding: 20px; border-radius: 8px; border-left: 5px solid #6c5ce7;">
                        <h3 style="margin-top:0;">Knowledge Check</h3>
                        <p>Complete the quiz below to test your understanding.</p>
                    </div>
                    <br />
                    <asp:Repeater ID="rptQuiz" runat="server" OnItemDataBound="rptQuiz_ItemDataBound">
                        <ItemTemplate>
                            <div class="quiz-question"
                                style="background: white; border: 1px solid #eee; padding: 20px; border-radius: 8px; margin-bottom: 15px;">
                                <h4 style="margin-top:0;">Q<%# Container.ItemIndex + 1 %>: <%# Eval("QuestionText") %>
                                </h4>
                                <asp:HiddenField ID="hfCorrect" runat="server" Value='<%# Eval("CorrectAnswer") %>' />
                                <asp:HiddenField ID="hfQuestionId" runat="server" Value='<%# Eval("QuestionId") %>' />
                                <asp:RadioButtonList ID="rblOptions" runat="server" CssClass="quiz-options"
                                    RepeatLayout="Flow">
                                </asp:RadioButtonList>
                                <asp:Label ID="lblFeedback" runat="server" Visible="false"
                                    style="display:block; margin-top:10px; padding:10px; border-radius:5px;">
                                </asp:Label>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Button ID="btnSubmitQuiz" runat="server" Text="Submit Answers"
                        CssClass="btn btn-primary btn-lg" OnClick="btnSubmitQuiz_Click" style="margin-top:20px;" />
                    <asp:Label ID="lblQuizResult" runat="server" Font-Bold="true" Font-Size="Large"
                        style="display:block; margin-top:15px;"></asp:Label>
                </asp:Panel>

                <!-- Navigation Buttons -->
                <div
                    style="margin-top: 40px; display: flex; justify-content: space-between; border-top: 1px solid #eee; padding-top: 20px;">
                    <asp:Button ID="btnPrev" runat="server" Text="Previous" CssClass="btn"
                        style="background:white; border:1px solid #ddd; color:#555;" OnClick="btnPrev_Click"
                        Visible="false" />
                    <asp:Button ID="btnNext" runat="server" Text="Next Lesson" CssClass="btn btn-primary"
                        OnClick="btnNext_Click" Visible="false" />
                </div>

            </div>
        </div>
    </asp:Content>