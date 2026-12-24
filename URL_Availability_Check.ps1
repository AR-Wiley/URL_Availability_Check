$root_path = "$env:USERPROFILE\Audit Logs"
$log_file = "Website_Log.log"
$log_path = Join-Path -Path $root_path -ChildPath $log_file
$url = @("https://www.example.com", 
    "https://www.google.com", 
    "https://www.yahoo.com")
$method = "Head"


function validate_root_path {

    param (
        [string]$path
    )

    if (!(Test-Path -Path $path)) {        
        try {
            New-Item -Path $path -ItemType Directory
        }
        catch {
            throw "Failed to Create $path : $_"
        }
    }
}

function validate_log_file {

    param (
        [string]$file
    )

    if (!(Test-Path -Path $file)) { 
        try {
            New-Item -Path $file -ItemType File
        }
        catch {
            throw "Failed to Create $file : $_"
        }
    }
}

function Website_Monitor {

    param (
        [array]$url,
        [string]$method
    )

    forEach ($i in $url) {
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        try {
            $response = Invoke-WebRequest -Uri $i -Method $method
            if ($response.StatusCode -eq 200) {
                $message = "$timestamp ; $i ; Site is up; SiteCode: $($response.StatusCode)"
            }
            else {
                $message = "$timestamp ; $i ; Site is down; SiteCode: $($response.StatusCode)"
            } 
        }
        catch {
            $message = "$timestamp ; $i ; Site is down or unreachable; $($_.Exception.Message)"
        }

        Add-Content -Path $log_path -Value $message
    }
}


function Main {

    validate_root_path $root_path
    validate_log_file $log_path
    Website_Monitor -url $url -method $method
}

Main


