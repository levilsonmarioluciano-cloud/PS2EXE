# PAINEL DO PROFESSOR PRO
# Aplicativo Windows Forms em PowerShell - funciona offline.
# Requer Windows PowerShell 5.1 ou PowerShell 7 no Windows.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$baseDir = Join-Path $env:APPDATA "PainelDoProfessorPro"
$dataDir = Join-Path $baseDir "Dados"
New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
$dataFile = Join-Path $dataDir "estudantes.json"

function Load-Students {
    if (Test-Path $dataFile) {
        try {
            $raw = Get-Content -Path $dataFile -Raw -Encoding UTF8
            if ($raw.Trim()) {
                $items = ConvertFrom-Json -InputObject $raw
                if ($null -ne $items) { return @($items) }
            }
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Não foi possível ler os dados guardados. Será criada uma lista vazia.", "Aviso") | Out-Null
        }
    }
    return @()
}
function Save-Students {
    $script:students | ConvertTo-Json -Depth 5 | Set-Content -Path $dataFile -Encoding UTF8
}
function Get-Average($student) {
    $marks = @()
    foreach ($key in @("Nota1","Nota2","Nota3")) {
        if ($null -ne $student.$key -and "$($student.$key)" -ne "") {
            $marks += [double]$student.$key
        }
    }
    if ($marks.Count -eq 0) { return $null }
    return [math]::Round((($marks | Measure-Object -Average).Average), 2)
}
function New-Label($text, $x, $y, $w, $h, $size=11, $color="#243247", $bold=$false) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x,$y)
    $l.Size = New-Object System.Drawing.Size($w,$h)
    $l.ForeColor = [System.Drawing.ColorTranslator]::FromHtml($color)
    $l.Font = New-Object System.Drawing.Font("Segoe UI",$size,[System.Drawing.FontStyle]$(if($bold){"Bold"}else{"Regular"}))
    return $l
}
function New-Button($text, $x, $y, $w, $h, $back="#1769AA") {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x,$y)
    $b.Size = New-Object System.Drawing.Size($w,$h)
    $b.FlatStyle = "Flat"; $b.FlatAppearance.BorderSize = 0
    $b.BackColor = [System.Drawing.ColorTranslator]::FromHtml($back)
    $b.ForeColor = [System.Drawing.Color]::White
    $b.Font = New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    return $b
}

$script:students = @(Load-Students)

$form = New-Object System.Windows.Forms.Form
$form.Text = "Painel do Professor Pro"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(1120,740)
$form.MinimumSize = New-Object System.Drawing.Size(980,650)
$form.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#F3F6FA")
$form.Font = New-Object System.Drawing.Font("Segoe UI",10)
$form.FormBorderStyle = "Sizable"

# Capa de entrada
$cover = New-Object System.Windows.Forms.Panel
$cover.Dock = "Fill"
$cover.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#10243E")
$form.Controls.Add($cover)

$gold = "#E7B84B"
$cover.Controls.Add((New-Label "✦  EDUCAÇÃO • ORGANIZAÇÃO • RESULTADOS" 72 72 650 30 11 $gold $true))
$cover.Controls.Add((New-Label "PAINEL DO" 70 170 650 62 34 "#FFFFFF" $true))
$cover.Controls.Add((New-Label "PROFESSOR PRO" 70 226 700 78 43 $gold $true))
$cover.Controls.Add((New-Label "A sua sala de aula, organizada num só lugar." 74 322 650 42 17 "#DCE7F4" $false))
$cover.Controls.Add((New-Label "Gestão de estudantes  •  Notas  •  Médias  •  Relatórios" 74 370 700 35 12 "#AFC3D9" $false))

# Cartão decorativo à direita
$hero = New-Object System.Windows.Forms.Panel
$hero.Location = New-Object System.Drawing.Point(760,135)
$hero.Size = New-Object System.Drawing.Size(250,300)
$hero.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#193858")
$cover.Controls.Add($hero)
$hero.Controls.Add((New-Label "🎓" 70 35 110 90 52 "#FFFFFF" $true))
$hero.Controls.Add((New-Label "ENSINAR" 45 145 160 30 18 "#FFFFFF" $true))
$hero.Controls.Add((New-Label "é construir" 45 180 160 28 13 "#DCE7F4" $false))
$hero.Controls.Add((New-Label "o futuro." 45 210 160 34 20 $gold $true))

$enter = New-Button "ENTRAR NO PAINEL   →" 74 465 260 54 "#C9952E"
$enter.Font = New-Object System.Drawing.Font("Segoe UI",11,[System.Drawing.FontStyle]::Bold)
$cover.Controls.Add($enter)
$cover.Controls.Add((New-Label "Versão offline • Os dados ficam guardados neste computador" 75 545 700 28 10 "#AFC3D9" $false))
$cover.Controls.Add((New-Label "PAINEL DO PROFESSOR PRO   |   2026" 75 630 500 25 9 "#7892AD" $true))

# Área principal
$main = New-Object System.Windows.Forms.Panel
$main.Dock = "Fill"
$main.Visible = $false
$main.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#F3F6FA")
$form.Controls.Add($main)

$sidebar = New-Object System.Windows.Forms.Panel
$sidebar.Dock = "Left"; $sidebar.Width = 225
$sidebar.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#10243E")
$main.Controls.Add($sidebar)
$sidebar.Controls.Add((New-Label "🎓  PROFESSOR PRO" 22 25 190 38 15 "#FFFFFF" $true))
$sidebar.Controls.Add((New-Label "GESTÃO ESCOLAR" 24 65 170 25 9 "#9FB5CC" $true))

$content = New-Object System.Windows.Forms.Panel
$content.Dock = "Fill"; $content.Padding = New-Object System.Windows.Forms.Padding(28)
$main.Controls.Add($content)

$script:pageTitle = New-Label "Visão geral" 28 24 700 42 24 "#182D45" $true
$content.Controls.Add($script:pageTitle)
$script:pageHint = New-Label "Bem-vindo! Aqui está o resumo da sua turma." 30 68 700 28 11 "#718096" $false
$content.Controls.Add($script:pageHint)

$script:cardsPanel = New-Object System.Windows.Forms.Panel
$script:cardsPanel.Location = New-Object System.Drawing.Point(28,112)
$script:cardsPanel.Size = New-Object System.Drawing.Size(800,110)
$script:cardsPanel.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#F3F6FA")
$content.Controls.Add($script:cardsPanel)

$script:grid = New-Object System.Windows.Forms.DataGridView
$script:grid.Location = New-Object System.Drawing.Point(28,245)
$script:grid.Size = New-Object System.Drawing.Size(800,330)
$script:grid.Anchor = "Top,Bottom,Left,Right"
$script:grid.BackgroundColor = [System.Drawing.Color]::White
$script:grid.BorderStyle = "None"
$script:grid.AllowUserToAddRows = $false
$script:grid.AllowUserToDeleteRows = $false
$script:grid.ReadOnly = $true
$script:grid.AutoSizeColumnsMode = "Fill"
$script:grid.SelectionMode = "FullRowSelect"
$script:grid.RowHeadersVisible = $false
$script:grid.EnableHeadersVisualStyles = $false
$script:grid.ColumnHeadersDefaultCellStyle.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#E7EEF6")
$script:grid.ColumnHeadersDefaultCellStyle.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#243247")
$script:grid.ColumnHeadersDefaultCellStyle.Font = New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
$content.Controls.Add($script:grid)

function Refresh-Grid {
    $rows = foreach ($s in $script:students) {
        $avg = Get-Average $s
        $status = if ($null -eq $avg) { "Sem notas" } elseif ($avg -ge 10) { "Aprovado" } else { "Apoio necessário" }
        [pscustomobject]@{
            Nome = $s.Nome
            Turma = $s.Turma
            Disciplina = $s.Disciplina
            Nota1 = $s.Nota1
            Nota2 = $s.Nota2
            Nota3 = $s.Nota3
            Media = if ($null -eq $avg) { "-" } else { $avg }
            Situacao = $status
        }
    }
    $script:grid.DataSource = $null
    if (@($rows).Count -gt 0) { $script:grid.DataSource = @($rows) }
    Update-Cards
}
function Update-Cards {
    $script:cardsPanel.Controls.Clear()
    $total = $script:students.Count
    $withGrades = @($script:students | Where-Object { $null -ne (Get-Average $_) })
    $approved = @($withGrades | Where-Object { (Get-Average $_) -ge 10 }).Count
    $avgAll = if ($withGrades.Count) { [math]::Round((($withGrades | ForEach-Object { Get-Average $_ } | Measure-Object -Average).Average),2) } else { 0 }
    $cardData = @(
        @{Title="ESTUDANTES";Value="$total";Color="#1769AA"},
        @{Title="APROVADOS";Value="$approved";Color="#20845A"},
        @{Title="MÉDIA GERAL";Value="$avgAll";Color="#C9952E"}
    )
    $x = 0
    foreach ($c in $cardData) {
        $p = New-Object System.Windows.Forms.Panel
        $p.Location = New-Object System.Drawing.Point($x,0); $p.Size = New-Object System.Drawing.Size(245,95)
        $p.BackColor = [System.Drawing.Color]::White
        $script:cardsPanel.Controls.Add($p)
        $p.Controls.Add((New-Label $c.Title 15 12 210 22 9 "#718096" $true))
        $p.Controls.Add((New-Label $c.Value 15 37 210 42 25 $c.Color $true))
        $x += 265
    }
}
function Show-Page($title, $hint) {
    $script:pageTitle.Text = $title
    $script:pageHint.Text = $hint
    $script:grid.Visible = $true
    $script:cardsPanel.Visible = $true
    Refresh-Grid
}
function Add-NavButton($text, $y, $action) {
    $b = New-Button $text 14 $y 195 43 "#193858"
    $b.TextAlign = "MiddleLeft"
    $b.Padding = New-Object System.Windows.Forms.Padding(12,0,0,0)
    $b.FlatAppearance.MouseOverBackColor = [System.Drawing.ColorTranslator]::FromHtml("#245078")
    $b.Add_Click($action)
    $sidebar.Controls.Add($b)
}
Add-NavButton "⌂   Visão geral" 112 { Show-Page "Visão geral" "Resumo do desempenho da sua turma." }
Add-NavButton "＋   Estudantes" 162 {
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Cadastrar estudante"; $dlg.Size = New-Object System.Drawing.Size(430,430)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false
    $fields = @()
    $labels = @("Nome completo","Turma","Disciplina","Nota 1 (0-20)","Nota 2 (0-20)","Nota 3 (0-20)")
    $y = 20
    foreach ($lab in $labels) {
        $dlg.Controls.Add((New-Label $lab 22 $y 150 25 10 "#243247" $true))
        $tb = New-Object System.Windows.Forms.TextBox
        $tb.Location = New-Object System.Drawing.Point(180,$y-3); $tb.Size = New-Object System.Drawing.Size(205,26)
        $dlg.Controls.Add($tb); $fields += $tb; $y += 48
    }
    $save = New-Button "GUARDAR ESTUDANTE" 180 315 205 42 "#20845A"
    $save.Add_Click({
        if ([string]::IsNullOrWhiteSpace($fields[0].Text)) {
            [System.Windows.Forms.MessageBox]::Show("Introduza o nome do estudante.","Dados em falta") | Out-Null; return
        }
        $new = [pscustomobject]@{Nome=$fields[0].Text.Trim();Turma=$fields[1].Text.Trim();Disciplina=$fields[2].Text.Trim();Nota1="";Nota2="";Nota3=""}
        for ($i=3; $i -le 5; $i++) {
            $v = $fields[$i].Text.Trim()
            if ($v -ne "") {
                $n = 0.0
                if (-not [double]::TryParse($v,[ref]$n) -or $n -lt 0 -or $n -gt 20) {
                    [System.Windows.Forms.MessageBox]::Show("As notas devem ser números entre 0 e 20.","Nota inválida") | Out-Null; return
                }
                $new.("Nota$($i-2)") = $n
            }
        }
        $script:students += $new
        Save-Students; Refresh-Grid; $dlg.Close()
    })
    $dlg.Controls.Add($save)
    $dlg.ShowDialog($form) | Out-Null
}
Add-NavButton "✎   Registar / editar notas" 212 {
    if ($script:students.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show("Cadastre primeiro um estudante.","Notas") | Out-Null; return }
    $names = @($script:students | ForEach-Object { $_.Nome })
    $pick = New-Object System.Windows.Forms.Form
    $pick.Text="Atualizar notas"; $pick.Size=New-Object System.Drawing.Size(390,330); $pick.StartPosition="CenterParent"
    $pick.Controls.Add((New-Label "Escolha o estudante" 22 20 300 25 11 "#243247" $true))
    $combo=New-Object System.Windows.Forms.ComboBox; $combo.Location=New-Object System.Drawing.Point(22,52); $combo.Size=New-Object System.Drawing.Size(325,28); $combo.DropDownStyle="DropDownList"
    [void]$combo.Items.AddRange([object[]]$names); $combo.SelectedIndex=0; $pick.Controls.Add($combo)
    $boxes=@()
    for($i=1;$i -le 3;$i++){
        $pick.Controls.Add((New-Label "Nota $i (0-20)" 22 (95+48*($i-1)) 120 24 10 "#243247" $true))
        $tb=New-Object System.Windows.Forms.TextBox; $tb.Location=New-Object System.Drawing.Point(160,(91+48*($i-1))); $tb.Size=New-Object System.Drawing.Size(185,26)
        $boxes += $tb; $pick.Controls.Add($tb)
    }
    $combo.Add_SelectedIndexChanged({
        $idx=$combo.SelectedIndex
        if($idx -ge 0){ for($j=0;$j -lt 3;$j++){ $boxes[$j].Text=[string]$script:students[$idx].("Nota$($j+1)") } }
    })
    for($j=0;$j -lt 3;$j++){ $boxes[$j].Text=[string]$script:students[0].("Nota$($j+1)") }
    $ok=New-Button "GUARDAR NOTAS" 160 245 185 38 "#20845A"
    $ok.Add_Click({
        $idx=$combo.SelectedIndex
        for($j=0;$j -lt 3;$j++){
            $v=$boxes[$j].Text.Trim()
            if($v -ne ""){
                $n=0.0
                if(-not [double]::TryParse($v,[ref]$n) -or $n -lt 0 -or $n -gt 20){[System.Windows.Forms.MessageBox]::Show("Use valores entre 0 e 20.","Nota inválida")|Out-Null;return}
                $script:students[$idx].("Nota$($j+1)")=$n
            } else { $script:students[$idx].("Nota$($j+1)")="" }
        }
        Save-Students; Refresh-Grid; $pick.Close()
    })
    $pick.Controls.Add($ok); $pick.ShowDialog($form)|Out-Null
}
Add-NavButton "📊   Relatório" 262 {
    $total=$script:students.Count
    $lines=@("PAINEL DO PROFESSOR PRO","Relatório escolar","Data: $(Get-Date -Format 'dd/MM/yyyy')","Total de estudantes: $total","")
    foreach($s in $script:students){
        $a=Get-Average $s
        $lines += "$($s.Nome) | Turma: $($s.Turma) | Média: $(if($null -eq $a){'Sem notas'}else{$a})"
    }
    $saveDlg=New-Object System.Windows.Forms.SaveFileDialog
    $saveDlg.Filter="Ficheiro de texto (*.txt)|*.txt"; $saveDlg.FileName="Relatorio_Turma.txt"
    if($saveDlg.ShowDialog() -eq "OK"){ $lines | Set-Content -Path $saveDlg.FileName -Encoding UTF8; [System.Windows.Forms.MessageBox]::Show("Relatório guardado com sucesso.","Relatório")|Out-Null }
}
Add-NavButton "🗑   Remover estudante" 312 {
    if($script:students.Count -eq 0){[System.Windows.Forms.MessageBox]::Show("Não existem estudantes.","Remover")|Out-Null;return}
    $names=@($script:students|ForEach-Object{$_.Nome})
    $choice=[System.Windows.Forms.MessageBox]::Show("Deseja remover o último estudante da lista? Para evitar apagar alguém por engano, esta ação remove apenas o último registo: $($names[-1])","Confirmar remoção",[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Warning)
    if($choice -eq [System.Windows.Forms.DialogResult]::Yes){$script:students=@($script:students | Select-Object -SkipLast 1);Save-Students;Refresh-Grid}
}
Add-NavButton "↩   Voltar à capa" 362 {
    $main.Visible=$false; $cover.Visible=$true
}
Add-NavButton "✕   Sair" 412 { $form.Close() }

$enter.Add_Click({
    $cover.Visible = $false
    $main.Visible = $true
    $main.BringToFront()
    Refresh-Grid
})
$form.Add_Shown({ $cover.BringToFront() })
[void]$form.ShowDialog()
