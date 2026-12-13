param(
    [string]$mac = $(throw "-mac is required. Please enter a MAC address or pass as first argument .\epm.ps1 -mac FF:FF:FF:FF:FF:FF -model MODEL"),
    [string]$model = $(throw "-model is required. Please enter a Model or pass as second argument .\epm.ps1 -mac FF:FF:FF:FF:FF:FF -model MODEL")
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ScriptDir

# Define full paths relative to that directory
$rrdtool     = "rrdtool\rrdtool.exe"
$rrdfile     = "tsdb.rrd"
$battery_png_w  = "battery_w.png"
$voltage_png  = "voltage.png"
$voltage_png_w  = "voltage_w.png"
$power_png_ac    = "power_ac.png"
$power_png_ac_w    = "power_ac_w.png"
$power_png_dc    = "power_dc.png"
$power_png_dc_w    = "power_dc_w.png"

if (-not (Test-Path $rrdfile)) {
$arguments = "create",  $rrdfile, "--step", "60", "DS:battery:GAUGE:120:0:100", "DS:ac_output:GAUGE:120:0:10000", "DS:ac_input:GAUGE:120:0:10000", "DS:dc_output:GAUGE:120:0:10000", "DS:dc_input:GAUGE:120:0:10000", "DS:ac_voltage:GAUGE:120:0:10000", "RRA:AVERAGE:0.5:1:2880", "RRA:AVERAGE:0.5:10:20160", "RRA:AVERAGE:0.5:60:1440"
& $rrdtool $arguments
}

while ($true) {
    try {
    # Run bluetti-read
    $output = & "bluetti-read.exe" -m "${mac}" -t "${model}"

    # Extract values
    $battery = ($output | Select-String "FieldName.BATTERY_SOC").ToString().Split(":")[1].Trim().TrimEnd("%")
    $ac_input = ($output | Select-String "FieldName.AC_INPUT_POWER").ToString().Split(":")[1].Trim().TrimEnd("W")
    $ac_output = ($output | Select-String "FieldName.AC_OUTPUT_POWER").ToString().Split(":")[1].Trim().TrimEnd("W")
    $dc_output = ($output | Select-String "FieldName.DC_OUTPUT_POWER").ToString().Split(":")[1].Trim().TrimEnd("W")
    $dc_input = ($output | Select-String "FieldName.DC_INPUT_POWER").ToString().Split(":")[1].Trim().TrimEnd("W")
    $ac_voltage = ($output | Select-String "FieldName.AC_INPUT_VOLTAGE").ToString().Split(":")[1].Trim().TrimEnd("V") -replace ".$"
    if (-not $ac_voltage) { $ac_voltage = 0 }

    # Update RRD
    $arguments = "update", $rrdfile, "N:${battery}:${ac_output}:${ac_input}:${dc_output}:${dc_input}:${ac_voltage}"
    & $rrdtool $arguments
    write-output $arguments

    $arguments = "graphv", $battery_png_w, "--start", "-1w", "--end", "now", "--height=500", "--width=1500", "--lower-limit", "0", "--alt-autoscale-max", "--right-axis", "1:0", "DEF:battery=${rrdfile}:battery:AVERAGE", "LINE2:battery#00A500:Battery SOC (%)", "AREA:battery#001200:", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $voltage_png_w, "--start", "-1w", "--end", "now", "--height=500", "--width=1500", "--right-axis", "1:0", "DEF:ac_v=${rrdfile}:ac_voltage:AVERAGE", "LINE2:ac_v#00A500:AC Input (V)", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $voltage_png, "--start", "-86400", "--end", "now", "--height=500", "--width=1500", "--right-axis", "1:0", "DEF:ac_v=${rrdfile}:ac_voltage:AVERAGE", "LINE2:ac_v#00A500:AC Input (V)", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $power_png_ac_w, "--start", "-1w", "--end", "now", "--height=500", "--width=1500", "--lower-limit", "0", "--alt-autoscale-max", "--right-axis", "1:0", "DEF:ac_out=${rrdfile}:ac_output:AVERAGE", "DEF:ac_in=${rrdfile}:ac_input:AVERAGE", "LINE2:ac_out#20FF7D:AC Output (W)", "LINE1:ac_in#00A500:AC Input (W)", "AREA:ac_in#0000AF00:", "AREA:ac_out#00F6B158:", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $power_png_ac, "--start", "-86400", "--end", "now", "--height=500", "--width=1500", "--lower-limit", "0", "--alt-autoscale-max", "--right-axis", "1:0", "DEF:ac_out=${rrdfile}:ac_output:AVERAGE", "DEF:ac_in=${rrdfile}:ac_input:AVERAGE", "LINE2:ac_out#20FF7D:AC Output (W)", "LINE1:ac_in#00A500:AC Input (W)", "AREA:ac_in#0000AF00:", "AREA:ac_out#00F6B158:", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $power_png_dc_w, "--start", "-1w", "--end", "now", "--height=500", "--width=1500", "--lower-limit", "0", "--alt-autoscale-max", "--right-axis", "1:0", "DEF:dc_out=${rrdfile}:dc_output:AVERAGE", "DEF:dc_in=${rrdfile}:dc_input:AVERAGE", "LINE2:dc_out#FFFFFF:DC Output (W)", "LINE1:dc_in#00A500:DC Input (W)", "AREA:dc_in#001200:", "AREA:dc_out#001200:", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    $arguments = "graphv", $power_png_dc, "--start", "-86400", "--end", "now", "--height=500", "--width=1500", "--lower-limit", "0", "--alt-autoscale-max", "--right-axis", "1:0", "DEF:dc_out=${rrdfile}:dc_output:AVERAGE", "DEF:dc_in=${rrdfile}:dc_input:AVERAGE", "LINE2:dc_out#FFFFFF:DC Output (W)", "LINE1:dc_in#00A500:DC Input (W)", "AREA:dc_in#001200:", "AREA:dc_out#001200:", "--color", "BACK#000000", "--color", "SHADEA#000000", "--color", "SHADEB#000000", "--color", "CANVAS#000000",  "--color", "GRID#545E17", "--color", "MGRID#545E17", "--color", "FONT#00A500", "--font", "DEFAULT:10:Courier"
    & $rrdtool $arguments

    Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host ""
    }
    catch {
        Write-Host "Error occurred: $_"
    }

    # Wait 120 seconds before next run
    Start-Sleep -Seconds 60
}
