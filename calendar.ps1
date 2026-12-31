# Draws the vibetopia calendar for a given day (default: today in Toronto)
param([datetime]$Date = [TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([datetime]::UtcNow,'Eastern Standard Time'), [string]$Out = "calendar.png")
Add-Type -AssemblyName System.Drawing
$en = [Globalization.CultureInfo]::InvariantCulture
$today=$Date.Day; $first=[int](Get-Date -Year $Date.Year -Month $Date.Month -Day 1).DayOfWeek
$days=[datetime]::DaysInMonth($Date.Year,$Date.Month); $pitch = if([math]::Ceiling(($first+$days)/7) -gt 5){11}else{13}
$S=128
$rand = New-Object Random 5
$cv = New-Object 'double[]' ($S*$S*3)
function Get-Rgb($hex){ $c=[Drawing.ColorTranslator]::FromHtml($hex); ,@([double]$c.R,[double]$c.G,[double]$c.B) }
function Mix($x,$y,$rgb,$al){ $x=[int]$x; $y=[int]$y; if($x -lt 0 -or $y -lt 0 -or $x -ge $S -or $y -ge $S){return}
  $i=($y*$S+$x)*3; for($k=0;$k -lt 3;$k++){ $cv[$i+$k] += ($rgb[$k]-$cv[$i+$k])*$al } }
function Shade($x,$y,$d){ $i=($y*$S+$x)*3; for($k=0;$k -lt 3;$k++){ $cv[$i+$k] += $d } }

# aged paper
$paper = @((Get-Rgb '#d9c592'),(Get-Rgb '#cfb57f'),(Get-Rgb '#e3d3a6'),(Get-Rgb '#c6a971'))
for($y=0;$y -lt $S;$y++){ for($x=0;$x -lt $S;$x++){ Mix $x $y $paper[0] 1 } }
for($n=0;$n -lt 1100;$n++){ $bx=$rand.Next(-4,$S); $by=$rand.Next(-3,$S); $c=$paper[$rand.Next(4)]; $w=$rand.Next(2,9); $h=$rand.Next(2,5)
  for($y=$by;$y -lt $by+$h;$y++){ for($x=$bx;$x -lt $bx+$w;$x++){ Mix $x $y $c 0.34 } } }

# painted brick-red header with a ragged lower edge
$reds=@((Get-Rgb '#8c3b2a'),(Get-Rgb '#a04a32'),(Get-Rgb '#752f24'),(Get-Rgb '#96553a'))
$edge=30
for($x=0;$x -lt $S;$x++){ if($rand.Next(4) -eq 0){ $edge += $rand.Next(-1,2) }; $edge=[math]::Max(28,[math]::Min(32,$edge))
  for($y=0;$y -lt $edge;$y++){ Mix $x $y $reds[0] 0.97 }
  Mix $x $edge $reds[2] 0.7; Mix $x ($edge+1) (Get-Rgb '#8a7048') 0.35 }
for($n=0;$n -lt 320;$n++){ $bx=$rand.Next(-3,$S); $by=$rand.Next(0,26); $c=$reds[$rand.Next(4)]; $w=$rand.Next(3,11)
  for($y=$by;$y -lt $by+$rand.Next(1,4);$y++){ for($x=$bx;$x -lt $bx+$w;$x++){ Mix $x $y $c 0.45 } } }

# hand lettering: strokes on a 4 x 6 grid
$F=@{
 '0'='10,30,41,45,36,16,05,01,10';'1'='11,20,26';'2'='01,10,30,41,42,06,46';'3'='00,40,22,42,44,36,06';'4'='36,30,04,44';'5'='40,00,02,32,43,45,36,06';'6'='30,12,04,05,16,36,45,44,33,04';'7'='00,40,16';'8'='10,30,41,33,13,01,10|13,04,05,16,36,45,44,33';'9'='42,13,02,01,10,30,41,42,44,26';
 'A'='06,01,10,30,41,46|03,43';'B'='00,06,36,45,44,33,03|00,30,41,42,33';'C'='41,30,10,01,05,16,36,45';'D'='00,06,26,44,42,20,00';'E'='40,00,06,46|03,33';'F'='40,00,06|03,33';'G'='41,30,10,01,05,16,36,45,43,23';'H'='00,06|40,46|03,43';'I'='10,30|20,26|16,36';'M'='06,00,23,40,46';'N'='06,00,46,40';'O'='10,30,41,45,36,16,05,01,10';'R'='06,00,30,41,42,33,03|23,46';'S'='41,30,10,01,02,13,33,44,45,36,16,05';'T'='00,40|20,26';'U'='00,05,16,36,45,40';'W'='00,16,23,36,40';'Y'='00,23,40|23,26';'!'='20,24|26,26';'?'='01,10,30,41,42,23,24|26,26';' '='';'J'='10,40|30,35,26,16,05';'L'='00,06,46';'P'='06,00,30,41,42,33,03';'V'='00,26,40' }
function Draw-Line($x0,$y0,$x1,$y1,$rgb,$al,$th){
  $n=[int]([math]::Max([math]::Abs($x1-$x0),[math]::Abs($y1-$y0)))+1
  for($i=0;$i -le $n;$i++){ $x=[math]::Round($x0+($x1-$x0)*$i/$n); $y=[math]::Round($y0+($y1-$y0)*$i/$n)
    $a=$al*(0.78+$rand.NextDouble()*0.3); Mix $x $y $rgb $a; if($th -gt 1){ Mix ($x+1) $y $rgb ($a*0.75) } }
}
function Write-Hand($text,$x,$y,$sx,$sy,$rgb,$al,$th,$slope,$gap){
  $cx=[double]$x; $cy=[double]$y
  foreach($ch in $text.ToCharArray()){
    $wob=$rand.Next(-1,2)*0.6
    if($F["$ch"]){ foreach($st in $F["$ch"].Split('|')){
      $pts=$st.Split(',') | ForEach-Object { ,@(($cx + [int]"$($_[0])"*$sx + ($rand.NextDouble()-0.5)*0.7),($cy+$wob + [int]"$($_[1])"*$sy + ($rand.NextDouble()-0.5)*0.7)) }
      for($i=0;$i -lt $pts.Count-1;$i++){ Draw-Line $pts[$i][0] $pts[$i][1] $pts[$i+1][0] $pts[$i+1][1] $rgb $al $th } } }
    $adv = if($ch -eq '1' -or $ch -eq '!'){3*$sx+$gap}else{4*$sx+$gap}
    $cx+=$adv; $cy+=([double]$slope)*$adv
  }
}

# month and year, then smeared out of focus
$cream=Get-Rgb '#e8d6a4'
$name=$Date.ToString('MMMM',$en).ToUpper(); $sx=[math]::Min(1.9,(92/$name.Length-3)/4)
Write-Hand $name 7 8 $sx 2.3 $cream 1 2 0 3
Write-Hand "$($Date.Year)" 96 3 1 1 (Get-Rgb '#d8a85a') 0.9 1 0 2
for($pass=0;$pass -lt 2;$pass++){
  $src=$cv.Clone()
  for($y=4;$y -lt 26;$y++){ for($x=3;$x -lt 98;$x++){ for($k=0;$k -lt 3;$k++){ $sum=0; foreach($dy in -1,0,1){ foreach($dx in -2,-1,0,1,2){ $sum+=$src[(($y+$dy)*$S+$x+$dx)*3+$k] } }; $cv[($y*$S+$x)*3+$k]=$sum/15 } } }
}
# nail holding it up
foreach($dy in -2..2){ foreach($dx in -2..2){ if($dx*$dx+$dy*$dy -le 5){ Mix (106+$dx) (19+$dy) (Get-Rgb '#4a3a30') 1 } } }
Mix 105 18 (Get-Rgb '#cfc8b8') 1; Mix 106 18 (Get-Rgb '#a39b8c') 1; foreach($i in 1..4){ Mix (107+$i) (21+$i) (Get-Rgb '#3a1a14') 0.45 }

$ink=Get-Rgb '#4a3524'; $pen=Get-Rgb '#8e2c22'; $pencil=Get-Rgb '#55504c'; $blue=Get-Rgb '#2f4a63'
$wd='S','M','T','W','T','F','S'
for($i=0;$i -lt 7;$i++){ Write-Hand $wd[$i] (7+$i*18) 35 1 0.9 $(if($i%6 -eq 0){$pen}else{$ink}) 0.8 1 0 1 }
Draw-Line 3 43 62 42 $ink 0.55 1; Draw-Line 62 42 124 44 $ink 0.55 1

for($d=1;$d -le $days;$d++){ $rand = New-Object Random (100+$d)
  $cell=$d+$first-1; $col=$cell%7; $row=[math]::Floor($cell/7)
  $x=4+$col*18+$rand.Next(-1,2); $y=49+$row*$pitch+$rand.Next(-1,2)
  Write-Hand "$d" ($(if($d -lt 10){$x+3}else{$x})) $y 1 1 $ink 0.85 1 0 2
  if($d -lt $today){
    $c= if($rand.Next(5) -eq 0){$pencil}else{$pen}
    $j={ $rand.Next(-2,3) }
    Draw-Line ($x-1+(& $j)) ($y-1+(& $j)) ($x+10+(& $j)) ($y+7+(& $j)) $c 0.72 1
    if($rand.Next(6) -ne 0){ Draw-Line ($x+10+(& $j)) ($y-1+(& $j)) ($x+(& $j)) ($y+8+(& $j)) $c 0.6 1 }
  }
  if($d -eq $today){ $mx=$x+5; $my=$y+3
    $px=$null
    for($t=0;$t -le 14.2;$t+=0.22){ $r=1 + 0.14*$t/14 ; $nx=$mx+[math]::Cos($t-2.4)*9*$r; $ny=$my+[math]::Sin($t-2.4)*6.6*$r + $(if($t -gt 6.3){0.8}else{0})
      if($px -ne $null){ Draw-Line $px $py $nx $ny $pen 0.95 1 }; $px=$nx; $py=$ny }
  }
}
# writing in the gaps and margins
$rand = New-Object Random 9
if($first -ge 2){
Write-Hand 'BUY' 5 46 1 0.8 $blue 0.9 1 0.03 1
Write-Hand 'BAIT' 11 54 1 0.8 $blue 0.9 1 -0.02 1 }
if($Date.Month -eq 12 -and $Date.Year -eq 2026){
Write-Hand 'NYE!' 96 101 1.5 1.3 $pen 1 1 -0.07 2
Draw-Line 93 105 86 105 $pen 0.9 1; Draw-Line 86 105 89 102 $pen 0.9 1; Draw-Line 86 105 89 108 $pen 0.9 1 }
Write-Hand 'FEED DOGS' 7 115 1 1 $pencil 0.95 1 0.012 2
Write-Hand 'MINE IRON!' 68 117 1 1 $blue 0.95 1 -0.035 2
Draw-Line 68 125 116 123 $blue 0.6 1

# coffee ring, fold creases, dim lower corner, curled tip
for($t=0;$t -lt 6.3;$t+=0.035){ if($t -lt 0.5 -or $t -gt 1.4){ $x=25+[math]::Cos($t)*15; $y=106+[math]::Sin($t)*14; Mix $x $y (Get-Rgb '#8a5a2c') (0.18+$rand.NextDouble()*0.2); Mix ($x+1) $y (Get-Rgb '#8a5a2c') 0.12 } }
for($x=0;$x -lt $S;$x++){ Shade $x 70 -13; Shade $x 71 9 }
for($y=32;$y -lt $S;$y++){ Shade 63 $y -9; Shade 64 $y 7 }
for($y=0;$y -lt $S;$y++){ for($x=0;$x -lt $S;$x++){ Shade $x $y (9 - ($x+$y)*0.11 + $rand.Next(-6,7)) } }
for($i=0;$i -lt 13;$i++){ for($j=0;$j -lt 13-$i;$j++){ $x=127-$j; $y=127-$i; Mix $x $y $(if($i+$j -ge 11){Get-Rgb '#f0e2b8'}else{Get-Rgb '#8d7248'}) $(if($i+$j -ge 11){0.95}else{0.7}) } }

$bmp = New-Object Drawing.Bitmap 384,384
$g=[Drawing.Graphics]::FromImage($bmp)
for($y=0;$y -lt $S;$y++){ for($x=0;$x -lt $S;$x++){ $i=($y*$S+$x)*3
  $v=0..2 | ForEach-Object { [int][math]::Max(0,[math]::Min(255,$cv[$i+$_])) }
  $br=New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255,$v[0],$v[1],$v[2])); $g.FillRectangle($br,$x*3,$y*3,3,3); $br.Dispose() } }
$g.Dispose()
$bmp.Save([IO.Path]::Combine($PWD.Path,$Out),[Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

