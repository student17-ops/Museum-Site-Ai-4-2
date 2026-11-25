# Збирає HTML-сторінки розділу «Статті» з файлів articles/0*.md:
#   articles/<назва>.html — сторінка кожної статті;
#   articles.html          — список статей.
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File .claude/build-articles.ps1
# Файл збережено в UTF-8 з BOM — інакше Windows PowerShell 5.1 зіпсує кирилицю.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Короткі описи й періоди для списку статей (за контент-планом)
$meta = @{
  '01' = @{ period = '1950–1956';    desc = 'Яким був перший комп''ютер України: тисячі скляних ламп, кімната завбільшки з клас і швидкість кишенькового калькулятора.' }
  '02' = @{ period = '1946–1953';    desc = 'Як невелика команда в зруйнованому монастирі під Києвом менш ніж за три роки збудувала комп''ютер.' }
  '03' = @{ period = '1948–1960';    desc = 'Катерина Шкабара будувала «мозок» машини, а Катерина Ющенко придумала, як із нею «розмовляти».' }
  '04' = @{ period = '1956–1971';    desc = 'Як у Києві комп''ютер уперше не лише рахував, а й допомагав керувати заводом.' }
  '05' = @{ period = '1963–1970-ті'; desc = '«Промінь» і «МИР» — комп''ютери, з якими інженер міг працювати сам, без окремих програмістів.' }
  '06' = @{ period = 'увесь період'; desc = 'Як перевіряти заяви на кшталт «перший у світі»: п''ять суперечок і чек-лист читача з трьох питань.' }
}

function Esc([string]$s) { $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;') }

function Fmt([string]$s) {
  $s = Esc $s
  $s = [regex]::Replace($s, '\*\*(.+?)\*\*', '<strong>$1</strong>')
  $s = [regex]::Replace($s, '\*(.+?)\*', '<em>$1</em>')
  $s
}

# Рядок Markdown -> HTML: посилання [текст](url) і [текст](<url>), **жирний**, *курсив*
function Inline([string]$s) {
  $script:links = @()
  $s = [regex]::Replace($s, '\[([^\]]+)\]\((?:<([^>]+)>|([^)\s]+))\)', [System.Text.RegularExpressions.MatchEvaluator]{
    param($m)
    $url = if ($m.Groups[2].Success) { $m.Groups[2].Value } else { $m.Groups[3].Value }
    $script:links += '<a href="' + (Esc $url) + '">' + (Fmt $m.Groups[1].Value) + '</a>'
    [string][char]1 + ($script:links.Count - 1) + [char]2
  })
  $s = Fmt $s
  [regex]::Replace($s, "\x01(\d+)\x02", [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $script:links[[int]$m.Groups[1].Value] })
}

$boxes = @{ 'Цікаво знати' = 'ЦІКАВО.TXT'; 'Для уроку' = 'УРОК.TXT' }

function Convert-Article([string]$md) {
  $out = New-Object System.Text.StringBuilder
  $para = @(); $list = $null; $box = $false; $sources = $false; $title = ''
  # Блоки викликаються через «. » (у тій самій області), тож змінні змінюються напряму
  $flushPara = { if ($para.Count) { [void]$out.AppendLine('<p>' + (Inline ($para -join ' ')) + '</p>'); $para = @() } }
  $flushList = { if ($list) { [void]$out.AppendLine("</$list>"); $list = $null } }
  $closeBox = { if ($box) { [void]$out.AppendLine('</div></aside>'); $box = $false } }
  foreach ($line in ($md -split "`r?`n")) {
    if ($line -match '^# (.+)$') { $title = $Matches[1].Trim(); continue }
    if ($line -match '^(## Джерела|Джерела:)\s*$') {
      . $flushPara; . $flushList; . $closeBox
      [void]$out.AppendLine('<section class="article-sources" aria-labelledby="sources-title">')
      [void]$out.AppendLine('<h2 id="sources-title">Джерела</h2>')
      $sources = $true
      continue
    }
    if ($line -match '^## (.+)$') {
      . $flushPara; . $flushList; . $closeBox
      $h = $Matches[1].Trim()
      if ($boxes.ContainsKey($h)) {
        [void]$out.AppendLine('<aside class="scm-window article-box" aria-label="' + (Esc $h) + '">')
        [void]$out.AppendLine('<div class="scm-window__bar"><span class="scm-window__title">' + $boxes[$h] + '</span><span class="scm-window__ctrl" aria-hidden="true"><i></i><i></i><i></i></span></div>')
        [void]$out.AppendLine('<div class="scm-window__body">')
        $box = $true
      }
      [void]$out.AppendLine('<h2>' + (Inline $h) + '</h2>')
      continue
    }
    if ($line -match '^- (.+)$') {
      . $flushPara
      if ($list -ne 'ul') { . $flushList; [void]$out.AppendLine('<ul>'); $list = 'ul' }
      [void]$out.AppendLine('<li>' + (Inline $Matches[1]) + '</li>')
      continue
    }
    if ($line -match '^\d+\. (.+)$') {
      . $flushPara
      if ($list -ne 'ol') { . $flushList; [void]$out.AppendLine('<ol>'); $list = 'ol' }
      [void]$out.AppendLine('<li>' + (Inline $Matches[1]) + '</li>')
      continue
    }
    if ($line.Trim() -eq '') { . $flushPara; . $flushList; continue }
    $para += $line.Trim()
  }
  . $flushPara; . $flushList; . $closeBox
  if ($sources) { [void]$out.AppendLine('</section>') }
  @{ title = $title; html = $out.ToString() }
}

# ---------- Спільні частини сторінки (з index.html) ----------
$icons = @'
<!-- Піксельні іконки дизайн-системи (сітка 16×16, колір — currentColor) -->
<svg width="0" height="0" style="position:absolute" aria-hidden="true" focusable="false">
  <symbol id="i-arrow-right" viewBox="0 0 16 16"><path fill="currentColor" d="M8 2h1v1h-1zM8 3h2v1h-2zM8 4h3v1h-3zM8 5h4v1h-4zM1 6h12v1h-12zM1 7h13v1h-13zM1 8h13v1h-13zM1 9h12v1h-12zM8 10h4v1h-4zM8 11h3v1h-3zM8 12h2v1h-2zM8 13h1v1h-1z"/></symbol>
  <symbol id="i-menu" viewBox="0 0 16 16"><path fill="currentColor" d="M1 3h14v1h-14zM1 4h14v1h-14zM1 7h14v1h-14zM1 8h14v1h-14zM1 11h14v1h-14zM1 12h14v1h-14z"/></symbol>
  <symbol id="i-monitor" viewBox="0 0 16 16"><path fill="currentColor" d="M1 1h14v1h-14zM1 2h1v1h-1zM14 2h1v1h-1zM1 3h1v1h-1zM3 3h1v1h-1zM14 3h1v1h-1zM1 4h1v1h-1zM4 4h1v1h-1zM14 4h1v1h-1zM1 5h1v1h-1zM3 5h1v1h-1zM6 5h3v1h-3zM14 5h1v1h-1zM1 6h1v1h-1zM14 6h1v1h-1zM1 7h1v1h-1zM14 7h1v1h-1zM1 8h1v1h-1zM14 8h1v1h-1zM1 9h14v1h-14zM6 10h4v1h-4zM6 11h4v1h-4zM3 12h10v1h-10zM3 13h10v1h-10z"/></symbol>
</svg>
'@

$head = @'
<!DOCTYPE html>
<html lang="uk">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{TITLE}}</title>
<meta name="description" content="{{DESC}}">
<link rel="preload" href="{{P}}assets/scm/fonts/Handjet-SemiBold.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="{{P}}assets/scm/fonts/Handjet-Medium.woff2" as="font" type="font/woff2" crossorigin>
<link rel="icon" href="{{P}}assets/favicon.svg" type="image/svg+xml">
<link rel="icon" href="{{P}}assets/favicon-32.png" sizes="32x32" type="image/png">
<link rel="apple-touch-icon" href="{{P}}assets/apple-touch-icon.png">
<link rel="stylesheet" href="{{P}}assets/scm/components/bundle.css">
<link rel="stylesheet" href="{{P}}assets/css/page.css">
<link rel="stylesheet" href="{{P}}assets/css/articles.css">
<script src="{{P}}assets/js/site.js" defer></script>
</head>
<body>

'@

$header = @'

<!-- Шапка -->
<header class="scm-header" data-theme="light">
  <div class="scm-header__in">
    <a class="scm-wordmark" href="{{P}}index.html" aria-label="Software and Computer Museum — на головну">
      <svg class="scm-icon" width="32" height="32" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true" focusable="false"><use href="#i-monitor"/></svg>
      <span><b>SCM</b><small>Software and Computer Museum</small></span>
    </a>
    <nav class="scm-header__nav" id="scm-nav" aria-label="Розділи сайту">
      <ul>
        <li><a href="{{P}}index.html#excursions">Екскурсії</a></li>
        <li><a href="{{P}}exhibits.html">Експонати</a></li>
        <li><a href="{{P}}courses.html">Курси</a></li>
        <li><a href="{{P}}articles.html" aria-current="page">Статті</a></li>
        <li><a href="{{P}}index.html#contacts">Контакти</a></li>
      </ul>
    </nav>
    <div class="scm-header__tools">
      <div class="scm-lang" role="group" aria-label="Мова сайту">
        <button class="scm-lang__opt" type="button" lang="uk" data-lang="ua" aria-pressed="true">UA</button>
        <button class="scm-lang__opt" type="button" lang="en" data-lang="en" aria-pressed="false">EN</button>
      </div>
      <a class="scm-btn scm-btn--primary scm-btn--md scm-header__cta" href="{{P}}index.html#booking"><span>Записатися</span></a>
      <button class="scm-header__menu" type="button" aria-expanded="false" aria-controls="scm-nav">
        <svg class="scm-icon" width="32" height="32" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true" focusable="false"><use href="#i-menu"/></svg>
        <span>Меню</span>
      </button>
    </div>
  </div>
</header>

<main>

'@

$footer = @'

</main>

<!-- Підвал -->
<footer class="scm-footer" data-theme="inverse">
  <div class="scm-footer__in">
    <a class="scm-wordmark" href="{{P}}index.html" aria-label="Software and Computer Museum — на головну">
      <svg class="scm-icon" width="32" height="32" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true" focusable="false"><use href="#i-monitor"/></svg>
      <span><b>SCM</b><small>Software and Computer Museum</small></span>
    </a>
    <p class="scm-footer__contacts">вул. Прикладна, 1, Київ<span class="scm-badge" title="Тимчасовий вміст — замінити перед запуском">Заглушка</span> · <a href="tel:+380675394095">067 539 4095</a></p>
    <div class="scm-lang" role="group" aria-label="Мова сайту">
      <button class="scm-lang__opt" type="button" lang="uk" data-lang="ua" aria-pressed="true">UA</button>
      <button class="scm-lang__opt" type="button" lang="en" data-lang="en" aria-pressed="false">EN</button>
    </div>
    <p class="scm-footer__copy">© 2026 Software and Computer Museum</p>
  </div>
</footer>

</body>
</html>
'@

$arrow = '<svg class="scm-icon" width="16" height="16" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true" focusable="false"><use href="#i-arrow-right"/></svg>'
$series = 'Перші комп''ютери України'

function Page([string]$p, [string]$title, [string]$desc, [string]$body) {
  ($head.Replace('{{TITLE}}', (Esc $title)).Replace('{{DESC}}', (Esc $desc)) + $icons + $header + $body + $footer).Replace('{{P}}', $p)
}

# ---------- Збираємо статті ----------
$files = Get-ChildItem (Join-Path $root 'articles') -Filter '0*.md' | Sort-Object Name
$items = @()
foreach ($f in $files) {
  $num = $f.Name.Substring(0, 2)
  $md = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  $a = Convert-Article $md
  $words = ([regex]::Matches(($md -split '(?m)^(?:## Джерела|Джерела:)\s*$')[0], "[\p{L}\p{N}'’-]+")).Count
  $items += [pscustomobject]@{
    num = $num; title = $a.title; html = $a.html; file = [IO.Path]::ChangeExtension($f.Name, '.html')
    period = $meta[$num].period; desc = $meta[$num].desc; minutes = [math]::Ceiling($words / 180)
  }
}

$total = $items.Count
for ($i = 0; $i -lt $total; $i++) {
  $it = $items[$i]
  $nav = New-Object System.Text.StringBuilder
  if ($i -gt 0) {
    $prev = $items[$i - 1]
    [void]$nav.AppendLine('    <a class="scm-btn scm-btn--secondary scm-btn--md" href="' + $prev.file + '" aria-label="Попередня стаття: «' + (Esc $prev.title) + '»"><span>Попередня стаття</span></a>')
  }
  [void]$nav.AppendLine('    <a class="scm-btn scm-btn--secondary scm-btn--md" href="../articles.html"><span>Усі статті</span></a>')
  if ($i -lt $total - 1) {
    $next = $items[$i + 1]
    [void]$nav.AppendLine('    <a class="scm-btn scm-btn--primary scm-btn--md" href="' + $next.file + '" aria-label="Наступна стаття: «' + (Esc $next.title) + '»"><span>Наступна стаття</span>' + $arrow + '</a>')
  }

  $body = @"
<!-- Заголовок статті -->
<section class="scm-hero" id="top" data-theme="inverse" aria-labelledby="hero-title">
  <div class="scm-hero__in hero-text">
    <p class="scm-prompt" aria-hidden="true">C:\MUSEUM\СТАТТІ&gt; type СТАТТЯ_$($it.num).TXT<span class="scm-cursor"></span></p>
    <h1 class="scm-display" id="hero-title">$(Esc $it.title)</h1>
    <p class="scm-lead">Серія «$series» · стаття $([int]$it.num) з $total · $($it.period) · ≈ $($it.minutes) хв читання</p>
  </div>
</section>

<!-- Текст статті (зібрано з articles/$($it.num)….md) -->
<section class="section" data-theme="light" aria-label="Текст статті">
  <div class="page-container">
<article class="article-body">
$($it.html)</article>
  <nav class="article-nav" aria-label="Інші статті серії">
$($nav.ToString())  </nav>
  </div>
</section>

"@
  $html = Page '../' "$($it.title) — Software and Computer Museum" $it.desc $body
  [IO.File]::WriteAllText((Join-Path $root "articles\$($it.file)"), $html, $utf8)
  Write-Host "articles/$($it.file)"
}

# ---------- Список статей ----------
$cards = New-Object System.Text.StringBuilder
foreach ($it in $items) {
  [void]$cards.AppendLine(@"

      <article class="scm-window article-card" aria-labelledby="art$($it.num)">
        <div class="scm-window__bar"><span class="scm-window__title">СТАТТЯ_$($it.num)</span><span class="scm-window__ctrl" aria-hidden="true"><i></i><i></i><i></i></span></div>
        <div class="scm-window__body">
          <h3 class="scm-window__heading" id="art$($it.num)">$(Esc $it.title)</h3>
          <p class="article-card__meta">$($it.period) · ≈ $($it.minutes) хв</p>
          <p class="article-card__desc">$(Esc $it.desc)</p>
        </div>
        <div class="scm-window__footer">
          <a class="scm-btn scm-btn--primary scm-btn--md scm-btn--block" href="articles/$($it.file)" aria-label="Читати статтю «$(Esc $it.title)»"><span>Читати статтю</span>$arrow</a>
        </div>
      </article>
"@)
}

$listBody = @"
<!-- Перший екран -->
<section class="scm-hero" id="top" data-theme="inverse" aria-labelledby="hero-title">
  <div class="scm-hero__in hero-text">
    <p class="scm-prompt" aria-hidden="true">C:\MUSEUM\СТАТТІ&gt; dir<span class="scm-cursor"></span></p>
    <h1 class="scm-display" id="hero-title">Статті</h1>
    <p class="scm-lead">Історії про техніку та людей, які її створювали. Пишемо просто й без жаргону — їх зручно читати разом із дітьми.</p>
  </div>
</section>

<!-- Серія статей -->
<section class="section section--alt" id="series" data-theme="light" aria-labelledby="series-title">
  <div class="page-container">
    <header class="scm-section-header section-head">
      <p class="scm-prompt" aria-hidden="true">C:\MUSEUM\СТАТТІ&gt; dir /w</p>
      <h2 class="scm-h2" id="series-title">$series</h2>
      <p class="scm-lead">$total статей — від кімнати з тисячами ламп до комп'ютера для інженера. Читайте по порядку або з будь-якої.</p>
    </header>
    <div class="scm-grid">
$($cards.ToString())
    </div>
  </div>
</section>

"@
$html = Page '' 'Статті — Software and Computer Museum' "Серія статей «$series»: перші комп'ютери, їхні творці й те, як перевіряти гучні заяви про історію." $listBody
[IO.File]::WriteAllText((Join-Path $root 'articles.html'), $html, $utf8)
Write-Host 'articles.html'
