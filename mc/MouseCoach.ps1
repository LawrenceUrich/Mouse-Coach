# ==============================================================================
#                              MOUSE COACH V1.0 -
# ==============================================================================

# 1. Limpeza de memória
Remove-Variable -Name isRunning, selectedSeconds, elapsedTimeMs, totalActiveSeconds, moveCount -ErrorAction SilentlyContinue -Scope Script

# 2. Configurações de Encoding (CRÍTICO PARA EMOJIS)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# --- PALETA DE CORES (NEON CYBER) ---
$cBorder  = [System.Drawing.Color]::FromArgb(0, 140, 255)     # Azul Neon (A borda bonita)
$cBack    = [System.Drawing.Color]::FromArgb(15, 15, 15)      # Preto Profundo
$cPanel   = [System.Drawing.Color]::FromArgb(30, 30, 30)      # Painéis
$cText    = [System.Drawing.Color]::White                   # Texto Branco
$cGray    = [System.Drawing.Color]::FromArgb(160, 160, 160)   # Texto Cinza
$cDanger  = [System.Drawing.Color]::FromArgb(220, 40, 40)     # Vermelho
$cAccent  = [System.Drawing.Color]::FromArgb(0, 140, 255)     # Azul Destaque

# --- VARIÁVEIS ---
$script:isRunning = $false          
$script:selectedSeconds = 5         
$script:elapsedTimeMs = 0           
$script:totalActiveSeconds = 0      
$script:moveCount = 0               

# --- JANELA PRINCIPAL (SEM BORDA PADRÃO) ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Mouse Coach"
$form.Size = New-Object System.Drawing.Size(350, 600)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "None" # <--- Aqui volta a borda (sem a barra branca do Windows)
$form.BackColor = $cBorder     # O fundo vira a borda azul
$form.Padding = New-Object System.Windows.Forms.Padding(2) # Espessura da borda neon
$form.Icon = [System.Drawing.SystemIcons]::Shield 

# Painel interno (Preto)
$mainPanel = New-Object System.Windows.Forms.Panel
$mainPanel.Dock = "Fill"
$mainPanel.BackColor = $cBack
$form.Controls.Add($mainPanel)

# --- SYSTEM TRAY ---
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Icon = [System.Drawing.SystemIcons]::Shield 
$notifyIcon.Text = "Mouse Coach"
$notifyIcon.Visible = $true 

$notifyIcon.Add_MouseDoubleClick({
    $form.WindowState = "Normal"
    $form.Activate()
})

# --- LÓGICA DE ARRASTAR JANELA (Necessária por estar sem borda) ---
$isDragging = $false; $dragStart = $null
$dragHandler = { 
    if ($script:isDragging) {
        $p = [System.Windows.Forms.Cursor]::Position
        $form.Location = New-Object System.Drawing.Point(($p.X - $script:dragStart.X), ($p.Y - $script:dragStart.Y))
    } 
}
$mainPanel.Add_MouseDown({ $script:isDragging = $true; $script:dragStart = $_.Location })
$mainPanel.Add_MouseMove($dragHandler)
$mainPanel.Add_MouseUp({ $script:isDragging = $false })

# --- BOTÕES DE JANELA CUSTOMIZADOS ---
# Fechar (X)
$btnClose = New-Object System.Windows.Forms.Label
$btnClose.Text = "X"
$btnClose.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$btnClose.ForeColor = $cGray
$btnClose.Location = New-Object System.Drawing.Point(325, 5)
$btnClose.Size = New-Object System.Drawing.Size(25, 25)
$btnClose.Cursor = [System.Windows.Forms.Cursors]::Hand
$btnClose.Add_Click({ 
    $script:isRunning = $false
    $notifyIcon.Dispose()
    $form.Close() 
})
$mainPanel.Controls.Add($btnClose)

# Minimizar (_)
$btnMin = New-Object System.Windows.Forms.Label
$btnMin.Text = "_"
$btnMin.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$btnMin.ForeColor = $cGray
$btnMin.Location = New-Object System.Drawing.Point(300, 2)
$btnMin.Size = New-Object System.Drawing.Size(25, 25)
$btnMin.Cursor = [System.Windows.Forms.Cursors]::Hand
$btnMin.Add_Click({
    # Minimiza para a barra de tarefas (Seguro e não crasha)
    $form.WindowState = "Minimized"
})
$mainPanel.Controls.Add($btnMin)

# --- TÍTULO E EMOJIS ---
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "MOUSE COACH"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $cBorder 
$lblTitle.Location = New-Object System.Drawing.Point(10, 25)
$lblTitle.Size = New-Object System.Drawing.Size(320, 35)
$lblTitle.TextAlign = "MiddleCenter"
$mainPanel.Controls.Add($lblTitle)

$lblEmoji = New-Object System.Windows.Forms.Label
$lblEmoji.Text = " 🐭 __--__ 🏃‍♂️"
$lblEmoji.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 12) 
$lblEmoji.ForeColor = $cText
$lblEmoji.Location = New-Object System.Drawing.Point(10, 60)
$lblEmoji.Size = New-Object System.Drawing.Size(320, 30)
$lblEmoji.TextAlign = "MiddleCenter"
$mainPanel.Controls.Add($lblEmoji)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = "Status: Aguardando..."
$lblStatus.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$lblStatus.ForeColor = $cGray
$lblStatus.Location = New-Object System.Drawing.Point(10, 90)
$lblStatus.Size = New-Object System.Drawing.Size(320, 20)
$lblStatus.TextAlign = "MiddleCenter"
$mainPanel.Controls.Add($lblStatus)

# --- TEMPO ---
$lblTimeTitle = New-Object System.Windows.Forms.Label
$lblTimeTitle.Text = "INTERVALO DE TREINO"
$lblTimeTitle.Font = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
$lblTimeTitle.ForeColor = $cGray
$lblTimeTitle.Location = New-Object System.Drawing.Point(0, 120)
$lblTimeTitle.Size = New-Object System.Drawing.Size(350, 20)
$lblTimeTitle.TextAlign = "MiddleCenter"
$mainPanel.Controls.Add($lblTimeTitle)

$btnMinus = New-Object System.Windows.Forms.Button
$btnMinus.Text = "-"
$btnMinus.Font = New-Object System.Drawing.Font("Consolas", 16, [System.Drawing.FontStyle]::Bold)
$btnMinus.Size = New-Object System.Drawing.Size(50, 45)
$btnMinus.Location = New-Object System.Drawing.Point(40, 145)
$btnMinus.FlatStyle = "Flat"; $btnMinus.FlatAppearance.BorderSize = 0
$btnMinus.BackColor = $cPanel; $btnMinus.ForeColor = $cText
$mainPanel.Controls.Add($btnMinus)

$lblValue = New-Object System.Windows.Forms.Label
$lblValue.Text = "5s"
$lblValue.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$lblValue.ForeColor = $cText
$lblValue.Location = New-Object System.Drawing.Point(95, 145)
$lblValue.Size = New-Object System.Drawing.Size(160, 45)
$lblValue.TextAlign = "MiddleCenter"
$lblValue.BackColor = $cPanel
$mainPanel.Controls.Add($lblValue)

$btnPlus = New-Object System.Windows.Forms.Button
$btnPlus.Text = "+"
$btnPlus.Font = New-Object System.Drawing.Font("Consolas", 16, [System.Drawing.FontStyle]::Bold)
$btnPlus.Size = New-Object System.Drawing.Size(50, 45)
$btnPlus.Location = New-Object System.Drawing.Point(260, 145)
$btnPlus.FlatStyle = "Flat"; $btnPlus.FlatAppearance.BorderSize = 0
$btnPlus.BackColor = $cPanel; $btnPlus.ForeColor = $cText
$mainPanel.Controls.Add($btnPlus)

# --- PRESETS ---
function New-PresetButton ($text, $xPos) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $btn.Size = New-Object System.Drawing.Size(65, 30)
    $btn.Location = New-Object System.Drawing.Point($xPos, 205)
    $btn.FlatStyle = "Flat"; $btn.FlatAppearance.BorderSize = 1
    $btn.FlatAppearance.BorderColor = $cPanel; $btn.ForeColor = $cBorder
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $mainPanel.Controls.Add($btn)
    return $btn
}
$btnP5s  = New-PresetButton "5s" 35
$btnP30s = New-PresetButton "30s" 105
$btnP1m  = New-PresetButton "1m" 175
$btnP5m  = New-PresetButton "5m" 245

# --- OPÇÕES ---
$chkGhost = New-Object System.Windows.Forms.CheckBox
$chkGhost.Text = "  Modo Ghost (1px)"
$chkGhost.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$chkGhost.ForeColor = $cText
$chkGhost.Location = New-Object System.Drawing.Point(50, 255)
$chkGhost.Size = New-Object System.Drawing.Size(250, 30)
$chkGhost.Cursor = [System.Windows.Forms.Cursors]::Hand
$mainPanel.Controls.Add($chkGhost)

$lblOpacity = New-Object System.Windows.Forms.Label
$lblOpacity.Text = "Transparencia"
$lblOpacity.Font = New-Object System.Drawing.Font("Segoe UI", 8)
$lblOpacity.ForeColor = $cGray
$lblOpacity.Location = New-Object System.Drawing.Point(40, 290)
$lblOpacity.Size = New-Object System.Drawing.Size(260, 15)
$mainPanel.Controls.Add($lblOpacity)

$trackOp = New-Object System.Windows.Forms.TrackBar
$trackOp.Location = New-Object System.Drawing.Point(35, 305)
$trackOp.Size = New-Object System.Drawing.Size(290, 45)
$trackOp.Minimum = 20; $trackOp.Maximum = 100; $trackOp.Value = 100
$trackOp.TickStyle = "None"; $trackOp.BackColor = $cBack
$mainPanel.Controls.Add($trackOp)
$trackOp.Add_Scroll({ 
    if (-not $form.IsDisposed) { $form.Opacity = $trackOp.Value / 100 }
})

# --- BARRA ---
$progBack = New-Object System.Windows.Forms.Panel
$progBack.Location = New-Object System.Drawing.Point(35, 360)
$progBack.Size = New-Object System.Drawing.Size(280, 6)
$progBack.BackColor = $cPanel
$mainPanel.Controls.Add($progBack)

$progFill = New-Object System.Windows.Forms.Panel
$progFill.Location = New-Object System.Drawing.Point(0, 0)
$progFill.Size = New-Object System.Drawing.Size(0, 6)
$progFill.BackColor = $cBorder
$progBack.Controls.Add($progFill)

# --- BOTÃO ---
$btnAction = New-Object System.Windows.Forms.Button
$btnAction.Text = "INICIAR TREINO"
$btnAction.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$btnAction.Size = New-Object System.Drawing.Size(280, 50)
$btnAction.Location = New-Object System.Drawing.Point(35, 380)
$btnAction.FlatStyle = "Flat"; $btnAction.FlatAppearance.BorderSize = 0
$btnAction.BackColor = $cBorder; $btnAction.ForeColor = "White"
$btnAction.Cursor = [System.Windows.Forms.Cursors]::Hand
$mainPanel.Controls.Add($btnAction)

# --- DASHBOARD ---
$pnlStats = New-Object System.Windows.Forms.Panel
$pnlStats.Location = New-Object System.Drawing.Point(20, 445)
$pnlStats.Size = New-Object System.Drawing.Size(310, 80)
$pnlStats.BackColor = $cPanel
$mainPanel.Controls.Add($pnlStats)

$lblCountTitle = New-Object System.Windows.Forms.Label
$lblCountTitle.Text = "MOVIMENTOS"
$lblCountTitle.Font = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
$lblCountTitle.ForeColor = $cGray
$lblCountTitle.Location = New-Object System.Drawing.Point(0, 10)
$lblCountTitle.Size = New-Object System.Drawing.Size(310, 20)
$lblCountTitle.TextAlign = "MiddleCenter"
$pnlStats.Controls.Add($lblCountTitle)

$lblCountVal = New-Object System.Windows.Forms.Label
$lblCountVal.Text = "0"
$lblCountVal.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
$lblCountVal.ForeColor = $cBorder
$lblCountVal.Location = New-Object System.Drawing.Point(0, 30)
$lblCountVal.Size = New-Object System.Drawing.Size(310, 35)
$lblCountVal.TextAlign = "MiddleCenter"
$pnlStats.Controls.Add($lblCountVal)

$lblTimeActiveVal = New-Object System.Windows.Forms.Label
$lblTimeActiveVal.Text = "00:00:00"
$lblTimeActiveVal.Font = New-Object System.Drawing.Font("Consolas", 10)
$lblTimeActiveVal.ForeColor = $cText
$lblTimeActiveVal.Location = New-Object System.Drawing.Point(0, 60)
$lblTimeActiveVal.Size = New-Object System.Drawing.Size(310, 20)
$lblTimeActiveVal.TextAlign = "MiddleCenter"
$pnlStats.Controls.Add($lblTimeActiveVal)

# --- LINKS SOCIAIS ---
$linkGithub = New-Object System.Windows.Forms.LinkLabel
$linkGithub.Text = "GitHub: LawrenceUrich"
$linkGithub.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$linkGithub.LinkColor = $cGray
$linkGithub.ActiveLinkColor = $cBorder
$linkGithub.Location = New-Object System.Drawing.Point(0, 535)
$linkGithub.Size = New-Object System.Drawing.Size(350, 20)
$linkGithub.TextAlign = "MiddleCenter"
$linkGithub.Cursor = [System.Windows.Forms.Cursors]::Hand
$linkGithub.Add_LinkClicked({ [System.Diagnostics.Process]::Start("https://github.com/LawrenceUrich/") })
$mainPanel.Controls.Add($linkGithub)

$linkLinkedin = New-Object System.Windows.Forms.LinkLabel
$linkLinkedin.Text = "LinkedIn: Leonardo Silva"
$linkLinkedin.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$linkLinkedin.LinkColor = $cGray
$linkLinkedin.ActiveLinkColor = $cBorder
$linkLinkedin.Location = New-Object System.Drawing.Point(0, 555)
$linkLinkedin.Size = New-Object System.Drawing.Size(350, 20)
$linkLinkedin.TextAlign = "MiddleCenter"
$linkLinkedin.Cursor = [System.Windows.Forms.Cursors]::Hand
$linkLinkedin.Add_LinkClicked({ [System.Diagnostics.Process]::Start("https://www.linkedin.com/in/leonardo-g-silva-353228210/") })
$mainPanel.Controls.Add($linkLinkedin)

# --- LÓGICA ---
$masterTimer = New-Object System.Windows.Forms.Timer
$masterTimer.Interval = 100 

$updateTimeDisplay = { 
    if ($script:selectedSeconds -ge 60) {
        $m = [math]::Floor($script:selectedSeconds / 60)
        $lblValue.Text = "${m}m"
    } else {
        $lblValue.Text = "$($script:selectedSeconds)s" 
    }
}
$btnMinus.Add_Click({ if($script:selectedSeconds -gt 1) { $script:selectedSeconds--; & $updateTimeDisplay }})
$btnPlus.Add_Click({ $script:selectedSeconds++; & $updateTimeDisplay })
$btnP5s.Add_Click({ $script:selectedSeconds = 5; & $updateTimeDisplay })
$btnP30s.Add_Click({ $script:selectedSeconds = 30; & $updateTimeDisplay })
$btnP1m.Add_Click({ $script:selectedSeconds = 60; & $updateTimeDisplay })
$btnP5m.Add_Click({ $script:selectedSeconds = 300; & $updateTimeDisplay })

$btnAction.Add_Click({
    if ($script:isRunning) {
        $script:isRunning = $false
        $masterTimer.Stop()
        $btnAction.Text = "INICIAR TREINO"; $btnAction.BackColor = $cBorder
        $lblStatus.Text = "Status: Aguardando..."; $lblStatus.ForeColor = $cGray
        $progFill.Width = 0 
        $script:elapsedTimeMs = 0
        $btnMinus.Enabled=$true; $btnPlus.Enabled=$true; $btnP5s.Enabled=$true; $btnP30s.Enabled=$true; $btnP1m.Enabled=$true; $btnP5m.Enabled=$true
    } else {
        $script:isRunning = $true
        $script:elapsedTimeMs = 0; $script:totalActiveSeconds = 0; $script:moveCount = 0
        $lblTimeActiveVal.Text = "00:00:00"; $lblCountVal.Text = "0"
        $masterTimer.Start()
        $btnAction.Text = "PARAR TREINO"; $btnAction.BackColor = $cDanger
        $lblStatus.Text = "Status: Em Execução..."; $lblStatus.ForeColor = $cBorder
        $btnMinus.Enabled=$false; $btnPlus.Enabled=$false; $btnP5s.Enabled=$false; $btnP30s.Enabled=$false; $btnP1m.Enabled=$false; $btnP5m.Enabled=$false
    }
})

$masterTimer.Add_Tick({
    try {
        if ($form.IsDisposed -or $null -eq $form) { $masterTimer.Stop(); return }
        [System.Windows.Forms.Application]::DoEvents()
        if (-not $script:isRunning) { return }

        $script:elapsedTimeMs += 100 
        
        if ($script:elapsedTimeMs % 1000 -eq 0) {
            $script:totalActiveSeconds++
            $ts = [TimeSpan]::FromSeconds($script:totalActiveSeconds)
            if (-not $form.IsDisposed) { $lblTimeActiveVal.Text = $ts.ToString("hh\:mm\:ss") }
        }

        $totalMsTarget = $script:selectedSeconds * 1000
        $newWidth = ($script:elapsedTimeMs * 280) / $totalMsTarget
        if ($newWidth -gt 280) { $newWidth = 280 }
        if (-not $form.IsDisposed) { $progFill.Width = [int]$newWidth }
        
        if ($script:elapsedTimeMs -ge $totalMsTarget) {
            $rawPos = [System.Windows.Forms.Cursor]::Position
            $posX = [int]$rawPos.X; $posY = [int]$rawPos.Y
            $dist = if ($chkGhost.Checked) { 1 } else { 10 }
            $rnd = New-Object Random
            $dir = if ($rnd.Next(0, 2) -eq 0) { 1 } else { -1 }
            $calcX = $posX + ($dist * $dir)
            
            [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point($calcX, $posY)
            if (-not $chkGhost.Checked) { Start-Sleep -Milliseconds 50; [System.Windows.Forms.Cursor]::Position = $rawPos } 
            else { [System.Windows.Forms.Cursor]::Position = $rawPos }
            
            $script:moveCount++
            if (-not $form.IsDisposed) { $lblCountVal.Text = "$script:moveCount" }
            $script:elapsedTimeMs = 0; if (-not $form.IsDisposed) { $progFill.Width = 0 }
        }
    } catch { } 
})

$form.ShowDialog() | Out-Null