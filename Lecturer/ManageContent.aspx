<%@ Page Title="Manage Course Content" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ManageContent.aspx.cs" Inherits="NoodleLearningSystem.Lecturer.ManageContent" ValidateRequest="false" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <!-- SortableJS for drag and drop -->
        <script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>

        <style>
            body {
                background: #f5f7fa;
            }

            .content-wrapper {
                max-width: 900px;
                margin: 0 auto;
                padding: 20px;
            }

            .page-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 30px;
            }

            .page-title-area {
                display: flex;
                align-items: center;
                gap: 15px;
            }

            .status-badge {
                font-size: 0.85em;
                padding: 6px 12px;
                border-radius: 20px;
                color: white;
                font-weight: 500;
            }

            .status-accepted {
                background: linear-gradient(135deg, #00b894, #00cec9);
            }

            .status-pending {
                background: linear-gradient(135deg, #fdcb6e, #e17055);
            }

            .status-draft {
                background: linear-gradient(135deg, #b2bec3, #636e72);
            }

            .status-rejected {
                background: linear-gradient(135deg, #d63031, #e17055);
            }

            /* Add Button Container */
            .add-button-container {
                background: linear-gradient(135deg, #6c5ce7, #a29bfe);
                border-radius: 12px;
                padding: 30px;
                text-align: center;
                cursor: pointer;
                transition: all 0.3s ease;
                opacity: 0.5;
                border: 2px dashed #fff;
                margin-bottom: 20px;
            }

            .add-button-container:hover {
                opacity: 1;
                transform: translateY(-2px);
                box-shadow: 0 8px 20px rgba(108, 92, 231, 0.3);
            }

            .add-button-container .add-icon {
                font-size: 48px;
                color: white;
                margin-bottom: 10px;
            }

            .add-button-container .add-text {
                color: white;
                font-size: 18px;
                font-weight: 600;
            }

            /* Content Container */
            .content-item {
                background: white;
                border-radius: 12px;
                margin-bottom: 20px;
                box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
                transition: all 0.3s ease;
                cursor: move;
            }

            .content-item:hover {
                box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
            }

            .content-item.sortable-ghost {
                opacity: 0.4;
            }

            .content-header {
                display: flex;
                align-items: center;
                padding: 20px;
                border-bottom: 1px solid #eee;
            }

            .expand-arrow {
                width: 40px;
                height: 40px;
                border-radius: 8px;
                background: #f8f9fa;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                margin-right: 15px;
                transition: all 0.3s ease;
                flex-shrink: 0;
            }

            .expand-arrow:hover {
                background: #e9ecef;
            }

            .expand-arrow.expanded {
                transform: rotate(90deg);
            }

            .expand-arrow svg {
                width: 20px;
                height: 20px;
            }

            .content-title-area {
                flex: 1;
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .content-type-badge {
                padding: 6px 12px;
                border-radius: 6px;
                font-size: 0.75em;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }

            .badge-lesson {
                background: linear-gradient(135deg, #00b894, #55efc4);
                color: white;
            }

            .badge-quiz {
                background: linear-gradient(135deg, #fdcb6e, #fab1a0);
                color: white;
            }

            .content-title {
                font-size: 1.1em;
                font-weight: 600;
                color: #2d3436;
                margin: 0;
            }

            .content-actions {
                display: flex;
                gap: 8px;
            }

            .action-btn {
                width: 36px;
                height: 36px;
                border-radius: 6px;
                border: none;
                background: #f8f9fa;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
                transition: all 0.2s ease;
            }

            .action-btn:hover {
                background: #e9ecef;
                transform: scale(1.1);
            }

            .action-btn.delete:hover {
                background: #ff7675;
                color: white;
            }

            .drag-handle {
                cursor: move;
                color: #95a5a6;
            }

            /* Content Body */
            .content-body {
                padding: 25px;
                display: none;
            }

            .content-body.expanded {
                display: block;
                animation: slideDown 0.3s ease;
            }

            @keyframes slideDown {
                from {
                    opacity: 0;
                    transform: translateY(-10px);
                }

                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            /* Form Styles */
            .form-section {
                margin-bottom: 20px;
            }

            .form-section label {
                display: block;
                font-weight: 600;
                color: #2d3436;
                margin-bottom: 8px;
                font-size: 0.95em;
            }

            .form-section input[type="text"],
            .form-section textarea,
            .form-section select {
                width: 100%;
                padding: 12px;
                border: 2px solid #e9ecef;
                border-radius: 8px;
                font-size: 0.95em;
                transition: border-color 0.3s ease;
            }

            .form-section input:focus,
            .form-section textarea:focus,
            .form-section select:focus {
                outline: none;
                border-color: #6c5ce7;
            }

            .form-section textarea {
                resize: vertical;
                min-height: 120px;
            }

            /* Quiz Question Box */
            .question-item {
                background: #f8f9fa;
                border-radius: 8px;
                padding: 20px;
                margin-bottom: 15px;
                border-left: 4px solid #6c5ce7;
            }

            .question-header {
                display: flex;
                justify-content: space-between;
                align-items: start;
                margin-bottom: 12px;
            }

            .question-text {
                font-weight: 600;
                color: #2d3436;
                margin: 0;
                flex: 1;
            }

            .question-meta {
                font-size: 0.85em;
                color: #636e72;
                margin-top: 5px;
            }

            .delete-question-btn {
                background: transparent;
                border: none;
                color: #d63031;
                cursor: pointer;
                font-size: 0.9em;
                padding: 4px 8px;
                border-radius: 4px;
                transition: all 0.2s ease;
            }

            .delete-question-btn:hover {
                background: #d63031;
                color: white;
            }

            .add-question-box {
                background: #f8f9fa;
                border-radius: 8px;
                padding: 20px;
                margin-top: 20px;
                border: 2px dashed #dfe6e9;
            }

            .add-question-box h6 {
                margin-top: 0;
                color: #2d3436;
                margin-bottom: 15px;
            }

            .question-options-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 10px;
                margin-top: 10px;
            }

            .inline-fields {
                display: flex;
                gap: 10px;
                margin-bottom: 10px;
            }

            .inline-fields>* {
                flex: 1;
            }

            /* Buttons */
            .btn-primary-custom {
                background: linear-gradient(135deg, #6c5ce7, #a29bfe);
                color: white;
                border: none;
                padding: 12px 24px;
                border-radius: 8px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
            }

            .btn-primary-custom:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(108, 92, 231, 0.4);
            }

            .btn-success-custom {
                background: linear-gradient(135deg, #00b894, #55efc4);
                color: white;
                border: none;
                padding: 10px 20px;
                border-radius: 8px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
            }

            .btn-success-custom:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(0, 184, 148, 0.4);
            }

            .btn-dark-custom {
                background: #2d3436;
                color: white;
                border: none;
                padding: 8px 16px;
                border-radius: 6px;
                font-size: 0.9em;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
            }

            .btn-dark-custom:hover {
                background: #636e72;
            }

            /* Modal */
            .modal-overlay {
                display: none;
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: rgba(0, 0, 0, 0.6);
                z-index: 9999;
                align-items: center;
                justify-content: center;
            }

            .modal-overlay.show {
                display: flex;
                animation: fadeIn 0.3s ease;
            }

            @keyframes fadeIn {
                from {
                    opacity: 0;
                }

                to {
                    opacity: 1;
                }
            }

            .modal-content {
                background: white;
                border-radius: 16px;
                padding: 30px;
                width: 90%;
                max-width: 500px;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
                animation: slideUp 0.3s ease;
            }

            @keyframes slideUp {
                from {
                    opacity: 0;
                    transform: translateY(30px);
                }

                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            .modal-header {
                margin-bottom: 25px;
            }

            .modal-header h3 {
                margin: 0;
                color: #2d3436;
                font-size: 1.5em;
            }

            .modal-body {
                margin-bottom: 25px;
            }

            .modal-footer {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
            }

            .btn-cancel {
                background: #dfe6e9;
                color: #2d3436;
                border: none;
                padding: 12px 24px;
                border-radius: 8px;
                font-weight: 600;
                cursor: pointer;
            }

            .btn-cancel:hover {
                background: #b2bec3;
            }

            .type-selector {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 15px;
                margin-bottom: 20px;
            }

            .type-option {
                padding: 20px;
                border: 2px solid #dfe6e9;
                border-radius: 12px;
                text-align: center;
                cursor: pointer;
                transition: all 0.3s ease;
            }

            .type-option:hover {
                border-color: #6c5ce7;
                background: #f8f7ff;
            }

            .type-option.selected {
                border-color: #6c5ce7;
                background: linear-gradient(135deg, #6c5ce7, #a29bfe);
                color: white;
            }

            .type-option .icon {
                font-size: 36px;
                margin-bottom: 10px;
            }

            .type-option .label {
                font-weight: 600;
                font-size: 1.1em;
            }

            .empty-state {
                text-align: center;
                padding: 60px 20px;
                color: #95a5a6;
            }

            .empty-state .icon {
                font-size: 64px;
                margin-bottom: 20px;
                opacity: 0.5;
            }

            .empty-state p {
                font-size: 1.1em;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
        <div class="content-wrapper">
            <!-- Page Header -->
            <div class="page-header">
                <div class="page-title-area">
                    <h2 id="pageTitle" runat="server" style="margin: 0;">Manage Content</h2>

                </div>
                <a href="ManageCourses.aspx" class="btn btn-outline-secondary">&lt; Back to Courses</a>

            </div>

            <% if (false) { /* Status check bypassed as requested */ %>

                <div class="alert alert-warning" role="alert">
                    <strong>Content Editing Restricted</strong><br />
                    This course is currently in "<%= CourseStatus %>" status. Content editing is only available for
                        accepted courses.
                        <% if (CourseStatus=="Draft" ) { %>
                            Please submit your course for review first.
                            <% } else if (CourseStatus=="PendingReview" ) { %>
                                Please wait for admin approval.
                                <% } %>
                </div>
                <% } else { %>

                    <!-- Add Button Container -->
                    <div class="add-button-container" onclick="showAddModal()">
                        <div class="add-icon">+</div>
                        <div class="add-text">Add Lesson or Quiz</div>
                    </div>

                    <!-- Content Items Container -->
                    <div id="contentList" class="sortable-container">
                        <asp:Repeater ID="rptModules" runat="server" OnItemDataBound="rptModules_ItemDataBound"
                            OnItemCommand="rptModules_ItemCommand">
                            <ItemTemplate>
                                <div class="content-item" data-id='<%# Eval("ModuleId") %>'>
                                    <div class="content-header">
                                        <div class="expand-arrow" onclick="toggleContent(this)">
                                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                <polyline points="9 18 15 12 9 6"></polyline>
                                            </svg>
                                        </div>
                                        <div class="content-title-area">
                                            <span class="drag-handle"
                                                style="font-family: monospace; font-size: 1.2em; margin-right: 10px; cursor: move;">::</span>

                                            <span
                                                class='content-type-badge <%# Eval("ModuleType").ToString() == "Lesson" ? "badge-lesson" : "badge-quiz" %>'>
                                                <%# Eval("ModuleType") %>
                                            </span>
                                            <h3 class="content-title">
                                                <%# Eval("Title") %>
                                            </h3>

                                        </div>
                                        <div class="content-actions">
                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="Remove"
                                                CommandArgument='<%# Eval("ModuleId") %>' CssClass="action-btn delete"
                                                OnClientClick="return confirm('Delete this item?');"
                                                CausesValidation="false">
                                                <span>Delete</span>

                                            </asp:LinkButton>
                                        </div>
                                    </div>

                                    <div class="content-body">
                                        <asp:HiddenField ID="hfModuleId" runat="server"
                                            Value='<%# Eval("ModuleId") %>' />
                                        <asp:HiddenField ID="hfType" runat="server" Value='<%# Eval("ModuleType") %>' />

                                        <!-- LESSON EDITOR -->
                                        <asp:Panel ID="pnlLesson" runat="server" Visible="false">
                                            <div class="form-section">
                                                <label>Video URL (YouTube Embed)</label>
                                                <asp:TextBox ID="txtVideo" runat="server" CssClass="form-control"
                                                    placeholder="https://www.youtube.com/embed/..."></asp:TextBox>
                                            </div>
                                            <div class="form-section">
                                                <label>Lesson Content</label>
                                                <asp:TextBox ID="txtContent" runat="server" CssClass="form-control"
                                                    TextMode="MultiLine" Rows="6"
                                                    placeholder="Enter lesson content, instructions, or notes here...">
                                                </asp:TextBox>
                                            </div>
                                            <asp:Button ID="btnSaveLesson" runat="server" Text="Save Lesson"
                                                CommandName="SaveLesson" CommandArgument='<%# Eval("ModuleId") %>'
                                                CssClass="btn-success-custom" CausesValidation="false" />

                                        </asp:Panel>

                                        <!-- QUIZ EDITOR -->
                                        <asp:Panel ID="pnlQuiz" runat="server" Visible="false">
                                            <h5 style="margin-top: 0; color: #2d3436;">Quiz Questions</h5>


                                            <asp:Repeater ID="rptQuestions" runat="server"
                                                OnItemCommand="rptQuestions_ItemCommand">

                                                <ItemTemplate>
                                                    <div class="question-item">
                                                        <div class="question-header">
                                                            <div style="flex: 1;">
                                                                <p class="question-text">Q<%# Container.ItemIndex + 1 %>
                                                                        : <%# Eval("QuestionText") %>
                                                                </p>
                                                                <div class="question-meta">
                                                                    Type: <strong>
                                                                        <%# Eval("QuestionType") %>
                                                                    </strong> |
                                                                    Correct Answer: <strong>
                                                                        <%# Eval("CorrectAnswer") %>
                                                                    </strong>
                                                                </div>
                                                                <%# (Eval("QuestionType").ToString()=="MCQ" )
                                                                    ? "<div style='margin-top: 10px; font-size: 0.85em; color: #636e72;'>A: "
                                                                    + Eval("OptionA") + " | B: " + Eval("OptionB")
                                                                    + " | C: " + Eval("OptionC") + " | D: " +
                                                                    Eval("OptionD") + "</div>" : "" %>
                                                            </div>
                                                            <asp:LinkButton ID="btnDelQ" runat="server"
                                                                CommandName="DeleteQuestion"
                                                                CommandArgument='<%# Eval("QuestionId") %>'
                                                                CssClass="delete-question-btn" CausesValidation="false">
                                                                X Remove

                                                            </asp:LinkButton>

                                                        </div>
                                                    </div>
                                                </ItemTemplate>
                                            </asp:Repeater>

                                            <!-- Add Question Form -->
                                            <div class="add-question-box">
                                                <h6>Add New Question</h6>

                                                <div class="form-section">
                                                    <asp:TextBox ID="txtQText" runat="server" CssClass="form-control"
                                                        placeholder="Enter your question here..."></asp:TextBox>
                                                </div>
                                                <div class="inline-fields">
                                                    <div>
                                                        <label style="font-size: 0.85em; margin-bottom: 5px;">Question
                                                            Type</label>
                                                        <asp:DropDownList ID="ddlQType" runat="server"
                                                            CssClass="form-control question-type-selector"
                                                            onchange="toggleOptions(this)">
                                                            <asp:ListItem Value="MCQ">Multiple Choice (A/B/C/D)
                                                            </asp:ListItem>
                                                            <asp:ListItem Value="Text">Short Answer / Paragraph
                                                            </asp:ListItem>
                                                        </asp:DropDownList>

                                                    </div>
                                                    <div>
                                                        <label style="font-size: 0.85em; margin-bottom: 5px;">Correct
                                                            Answer</label>
                                                        <asp:TextBox ID="txtAns" runat="server" CssClass="form-control"
                                                            placeholder="e.g., A or exact answer"></asp:TextBox>
                                                    </div>
                                                </div>
                                                <div class="question-options-grid">

                                                    <asp:TextBox ID="txtOptA" runat="server" CssClass="form-control"
                                                        placeholder="Option A"></asp:TextBox>
                                                    <asp:TextBox ID="txtOptB" runat="server" CssClass="form-control"
                                                        placeholder="Option B"></asp:TextBox>
                                                    <asp:TextBox ID="txtOptC" runat="server" CssClass="form-control"
                                                        placeholder="Option C"></asp:TextBox>
                                                    <asp:TextBox ID="txtOptD" runat="server" CssClass="form-control"
                                                        placeholder="Option D"></asp:TextBox>
                                                </div>
                                                <div style="margin-top: 15px;">
                                                    <asp:Button ID="btnAddQ" runat="server" Text="+ Add Question"
                                                        CommandName="AddQuestion"
                                                        CommandArgument='<%# Eval("ModuleId") %>'
                                                        CssClass="btn-dark-custom" CausesValidation="false" />
                                                </div>
                                            </div>
                                        </asp:Panel>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                        <div id="emptyState" class="empty-state" style="display: none;">
                            <!-- Icon removed -->

                            <p>No lessons or quizzes yet. Click the "+ Add" button above to get started!</p>
                        </div>
                    </div>

                    <% } %>
        </div>

        <!-- Add Content Modal -->
        <div id="addModal" class="modal-overlay">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>Add New Content</h3>
                </div>
                <div class="modal-body">
                    <div class="form-section">
                        <label>Select Type</label>
                        <div class="type-selector">
                            <div class="type-option" onclick="selectType('Lesson', this)">
                                <div class="icon">Lesson</div>

                                <div class="label">Lesson</div>
                            </div>
                            <div class="type-option" onclick="selectType('Quiz', this)">
                                <div class="icon">Quiz</div>

                                <div class="label">Quiz</div>
                            </div>
                        </div>
                    </div>
                    <div class="form-section">
                        <label>Title / Heading</label>
                        <asp:TextBox ID="txtNewTitle" runat="server" CssClass="form-control"
                            placeholder="e.g., Introduction to Variables"></asp:TextBox>
                    </div>
                    <asp:HiddenField ID="hfSelectedType" runat="server" />
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-cancel" onclick="hideAddModal()">Cancel</button>
                    <asp:Button ID="btnAddModule" runat="server" Text="Add Content" CssClass="btn-primary-custom"
                        OnClick="btnAddModule_Click" OnClientClick="return validateAdd();" />
                </div>
            </div>
        </div>

        <script>
            let selectedType = '';

            function showAddModal() {
                document.getElementById('addModal').classList.add('show');
                document.getElementById('<%= txtNewTitle.ClientID %>').value = '';
                selectedType = '';
                document.querySelectorAll('.type-option').forEach(opt => opt.classList.remove('selected'));
            }

            function hideAddModal() {
                document.getElementById('addModal').classList.remove('show');
            }

            function selectType(type, element) {
                selectedType = type;
                document.getElementById('<%= hfSelectedType.ClientID %>').value = type;
                document.querySelectorAll('.type-option').forEach(opt => opt.classList.remove('selected'));
                element.classList.add('selected');
            }

            function validateAdd() {
                const title = document.getElementById('<%= txtNewTitle.ClientID %>').value.trim();
                if (!selectedType) {
                    alert('Please select a content type (Lesson or Quiz)');
                    return false;
                }
                if (!title) {
                    alert('Please enter a title');
                    return false;
                }
                return true;
            }

            function toggleContent(arrow) {
                const contentItem = arrow.closest('.content-item');
                const contentBody = contentItem.querySelector('.content-body');

                arrow.classList.toggle('expanded');
                contentBody.classList.toggle('expanded');
            }

            // Initialize Sortable for drag and drop
            document.addEventListener('DOMContentLoaded', function () {
                const contentList = document.getElementById('contentList');
                if (contentList && contentList.children.length > 0) {
                    new Sortable(contentList, {
                        handle: '.drag-handle',
                        animation: 200,
                        ghostClass: 'sortable-ghost',
                        onEnd: function (evt) {
                            updateOrder();
                        }
                    });
                }

                // Check if empty
                checkEmpty();
            });

            function checkEmpty() {
                const contentList = document.getElementById('contentList');
                const emptyState = document.getElementById('emptyState');
                const items = contentList.querySelectorAll('.content-item');

                if (items.length === 0 && emptyState) {
                    emptyState.style.display = 'block';
                } else if (emptyState) {
                    emptyState.style.display = 'none';
                }
            }

            function updateOrder() {
                const items = document.querySelectorAll('.content-item');
                const orderData = [];

                items.forEach((item, index) => {
                    const moduleId = item.getAttribute('data-id');
                    orderData.push({ id: parseInt(moduleId), order: index + 1 });
                });

                // Send to server via Fetch API
                fetch('ManageContent.aspx/UpdateModuleOrder', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'Accept': 'application/json'
                    },
                    body: JSON.stringify({ items: orderData })
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.d === "Success") {
                            console.log('Order saved successfully');
                        } else {
                            console.error('Error saving order:', data.d);
                        }
                    })
                    .catch(error => console.error('Error:', error));
            }


            // Close modal when clicking outside
            document.getElementById('addModal')?.addEventListener('click', function (e) {
                if (e.target === this) {
                    hideAddModal();
                }
            });

            function toggleOptions(select) {
                const container = select.closest('.add-question-box') || select.closest('.question-item');
                if (!container) return;

                const optionsGrid = container.querySelector('.question-options-grid');
                if (optionsGrid) {
                    if (select.value === 'Text') {
                        optionsGrid.style.display = 'none';
                    } else {
                        optionsGrid.style.display = 'grid';
                    }
                }
            }

            // Init question types on load
            document.addEventListener('DOMContentLoaded', function () {
                document.querySelectorAll('.question-type-selector').forEach(select => {
                    toggleOptions(select);
                });
            });
        </script>

    </asp:Content>