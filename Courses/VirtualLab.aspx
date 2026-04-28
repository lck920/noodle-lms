<%@ Page Title="Virtual Lab" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="VirtualLab.aspx.cs" Inherits="NoodleLearningSystem.VirtualLab" ValidateRequest="false" %>

    <asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
        <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet" />
        <style>
            /* VirtualLab overrides main to be full-width */
            main {
                max-width: 100% !important;
                margin: 0 !important;
                padding: 0 16px !important;
            }
        </style>
    </asp:Content>

    <asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

        <!-- Guest / Unauthorized View -->
        <asp:Panel ID="pnlGuest" runat="server" Visible="false">
            <div class="guest-container">
                <h2>Access Restricted</h2>
                <p>Please login as a student to use the Virtual Lab environment.</p>
                <a href="/Auth/Login.aspx" class="btn-primary">Login to Access Lab</a>
            </div>
        </asp:Panel>

        <!-- Student Lab View -->
        <asp:Panel ID="pnlStudent" runat="server" Visible="false">
            <div class="lab-container">

                <!-- Top Bar -->
                <div class="top-bar">
                    <div class="top-bar-left">
                        <!-- Language Tabs -->
                        <div class="icon-group">
                            <button type="button" class="icon-btn tab-active"
                                onclick="switchTab('html', this)">HTML</button>
                            <button type="button" class="icon-btn" onclick="switchTab('python', this)">Python</button>
                            <button type="button" class="icon-btn" onclick="switchTab('java', this)">Java</button>
                        </div>
                        <!-- Run Button -->
                        <button id="btnRun" type="button" class="btn-run">
                            <span class="material-icons" style="font-size:1rem;">play_arrow</span> Run
                        </button>
                    </div>
                    <div class="top-bar-right">
                        <span class="material-icons" style="font-size:1rem; color:#6b7280;">aspect_ratio</span>
                        Result: <span id="resSizeText" style="color:#e2e8f0; font-weight:700;">600 × 400</span>
                    </div>
                </div>

                <!-- HTML Workspace -->
                <div id="htmlWorkspace" class="lab-workspace">
                    <div class="editor-pane">
                        <div class="pane-header">
                            <span>Editor</span>
                        </div>
                        <textarea id="htmlEditor" class="code-textarea" spellcheck="false">&lt;!DOCTYPE html&gt;
&lt;html&gt;
&lt;head&gt;
&lt;title&gt;Page Title&lt;/title&gt;
&lt;/head&gt;
&lt;body&gt;

&lt;h1&gt;My First Heading&lt;/h1&gt;
&lt;p&gt;My first paragraph.&lt;/p&gt;

&lt;/body&gt;
&lt;/html&gt;</textarea>
                    </div>

                    <div class="preview-pane">
                        <div class="pane-header">
                            <span>Live Preview</span>
                        </div>
                        <iframe id="livePreview" class="preview-iframe"></iframe>
                    </div>
                </div>

                <!-- Coming Soon Workspace -->
                <div id="comingSoonWorkspace" class="coming-soon-message">
                    <span class="material-icons"
                        style="font-size:3rem; color:#6b7280; margin-bottom:14px;">code_off</span>
                    <h3>Coming Soon</h3>
                    <p>This environment is under active development. Stay tuned!</p>
                </div>

            </div>

            <script>
                const htmlEditor = document.getElementById('htmlEditor');
                const livePreview = document.getElementById('livePreview');
                const btnRun = document.getElementById('btnRun');
                const resSizeText = document.getElementById('resSizeText');

                function updatePreview() {
                    const code = htmlEditor.value;
                    livePreview.srcdoc = code;
                    if (livePreview.offsetWidth > 0) {
                        resSizeText.textContent = livePreview.offsetWidth + ' \u00d7 ' + livePreview.offsetHeight;
                    }
                }

                if (btnRun) { btnRun.addEventListener('click', updatePreview); }

                function switchTab(lang, btnElement) {
                    document.querySelectorAll('.icon-btn').forEach(function (tab) {
                        tab.classList.remove('tab-active');
                    });
                    btnElement.classList.add('tab-active');

                    const htmlWorkspace = document.getElementById('htmlWorkspace');
                    const comingSoonWorkspace = document.getElementById('comingSoonWorkspace');

                    if (lang === 'html') {
                        htmlWorkspace.style.display = 'flex';
                        htmlWorkspace.style.flexDirection = window.innerWidth < 768 ? 'column' : 'row';
                        comingSoonWorkspace.style.display = 'none';
                        updatePreview();
                    } else {
                        htmlWorkspace.style.display = 'none';
                        comingSoonWorkspace.style.display = 'flex';
                    }
                }

                if (htmlEditor) {
                    updatePreview();
                    window.addEventListener('resize', function () {
                        if (livePreview.offsetWidth > 0) {
                            resSizeText.textContent = livePreview.offsetWidth + ' \u00d7 ' + livePreview.offsetHeight;
                        }
                    });
                }
            </script>
        </asp:Panel>

    </asp:Content>