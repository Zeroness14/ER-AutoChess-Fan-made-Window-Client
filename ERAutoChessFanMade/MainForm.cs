using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;
namespace ERAutoChessFanMade;
public sealed class MainForm : Form
{
    private const string HomeUrl = "https://erautochess.erworlds.app/";
    private readonly WebView2 browser = new() { Dock = DockStyle.Fill };
    private readonly ToolStrip toolbar = new() { GripStyle = ToolStripGripStyle.Hidden, ImageScalingSize = new Size(18, 18) };
    private readonly ToolStripLabel status = new("연결 준비 중...");
    private double zoom = 1.0;
    private bool fullScreen;
    private FormBorderStyle previousBorderStyle;
    private FormWindowState previousWindowState;
    private Rectangle previousBounds;

    public MainForm()
    {
        Text = "ER AutoChess Fan made";
        StartPosition = FormStartPosition.CenterScreen;
        MinimumSize = new Size(900, 620);
        Size = new Size(1440, 900);
        KeyPreview = true;
        BuildToolbar();
        Controls.Add(browser);
        Controls.Add(toolbar);
        toolbar.Dock = DockStyle.Top;
        Load += async (_, _) => await InitializeBrowserAsync();
        FormClosing += (_, _) => browser.Dispose();
        KeyDown += HandleShortcuts;
    }

    private void BuildToolbar()
    {
        AddButton("←", "뒤로", (_, _) => { if (browser.CanGoBack) browser.GoBack(); });
        AddButton("→", "앞으로", (_, _) => { if (browser.CanGoForward) browser.GoForward(); });
        AddButton("⟳", "새로고침 (Ctrl+R)", (_, _) => browser.Reload());
        toolbar.Items.Add(new ToolStripSeparator());
        AddButton("−", "축소 (Ctrl+-)", (_, _) => ChangeZoom(-0.1));
        AddButton("100%", "배율 초기화 (Ctrl+0)", (_, _) => SetZoom(1.0));
        AddButton("+", "확대 (Ctrl++)", (_, _) => ChangeZoom(0.1));
        toolbar.Items.Add(new ToolStripSeparator());
        AddButton("전체 화면", "전체 화면 (F11)", (_, _) => ToggleFullScreen());
        AddButton("홈", "게임 첫 화면", (_, _) => browser.CoreWebView2?.Navigate(HomeUrl));
        toolbar.Items.Add(new ToolStripSeparator());
        status.Alignment = ToolStripItemAlignment.Right;
        toolbar.Items.Add(status);
    }

    private void AddButton(string text, string tooltip, EventHandler click)
    {
        var button = new ToolStripButton(text) { ToolTipText = tooltip, DisplayStyle = ToolStripItemDisplayStyle.Text };
        button.Click += click;
        toolbar.Items.Add(button);
    }

    private async Task InitializeBrowserAsync()
    {
        try
        {
            var profile = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "ERAutoChessFanMade", "WebView2");
            Directory.CreateDirectory(profile);
            var environment = await CoreWebView2Environment.CreateAsync(null, profile);
            await browser.EnsureCoreWebView2Async(environment);
            browser.CoreWebView2.Settings.AreDevToolsEnabled = true;
            browser.CoreWebView2.Settings.AreDefaultContextMenusEnabled = true;
            browser.CoreWebView2.Settings.IsStatusBarEnabled = false;
            browser.CoreWebView2.Settings.IsZoomControlEnabled = false;
            browser.CoreWebView2.DocumentTitleChanged += (_, _) =>
            {
                var pageTitle = browser.CoreWebView2.DocumentTitle;
                Text = string.IsNullOrWhiteSpace(pageTitle) ? "ER AutoChess Fan made" : $"{pageTitle} - ER AutoChess Fan made";
            };
            browser.CoreWebView2.NavigationStarting += (_, _) => status.Text = "페이지 불러오는 중...";
            browser.CoreWebView2.NavigationCompleted += (_, e) => status.Text = e.IsSuccess ? "접속됨" : $"접속 오류: {e.WebErrorStatus}";
            browser.CoreWebView2.Navigate(HomeUrl);
            SetZoom(zoom);
        }
        catch (WebView2RuntimeNotFoundException)
        {
            MessageBox.Show("Microsoft Edge WebView2 Runtime이 설치되어 있지 않습니다.\n공식 설치 페이지에서 Evergreen Runtime을 설치한 뒤 다시 실행해 주세요.", "WebView2 Runtime 필요", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            Close();
        }
        catch (Exception ex)
        {
            MessageBox.Show($"게임을 시작하지 못했습니다.\n\n{ex.Message}", "실행 오류", MessageBoxButtons.OK, MessageBoxIcon.Error);
            Close();
        }
    }

    private void ChangeZoom(double delta) => SetZoom(Math.Clamp(zoom + delta, 0.5, 2.0));
    private void SetZoom(double value) { zoom = Math.Clamp(value, 0.5, 2.0); browser.ZoomFactor = zoom; }

    private void HandleShortcuts(object? sender, KeyEventArgs e)
    {
        if (e.KeyCode == Keys.F11) { ToggleFullScreen(); e.Handled = true; }
        else if (e.Control && e.KeyCode == Keys.R) { browser.Reload(); e.Handled = true; }
        else if (e.Control && e.KeyCode == Keys.D0) { SetZoom(1.0); e.Handled = true; }
        else if (e.Control && (e.KeyCode == Keys.Oemplus || e.KeyCode == Keys.Add)) { ChangeZoom(0.1); e.Handled = true; }
        else if (e.Control && (e.KeyCode == Keys.OemMinus || e.KeyCode == Keys.Subtract)) { ChangeZoom(-0.1); e.Handled = true; }
        else if (e.Alt && e.KeyCode == Keys.Left && browser.CanGoBack) { browser.GoBack(); e.Handled = true; }
        else if (e.Alt && e.KeyCode == Keys.Right && browser.CanGoForward) { browser.GoForward(); e.Handled = true; }
    }

    private void ToggleFullScreen()
    {
        if (!fullScreen)
        {
            previousBorderStyle = FormBorderStyle; previousWindowState = WindowState; previousBounds = Bounds;
            FormBorderStyle = FormBorderStyle.None; WindowState = FormWindowState.Maximized; toolbar.Visible = false; fullScreen = true;
        }
        else
        {
            toolbar.Visible = true; FormBorderStyle = previousBorderStyle; WindowState = FormWindowState.Normal;
            Bounds = previousBounds; WindowState = previousWindowState; fullScreen = false;
        }
    }
}
