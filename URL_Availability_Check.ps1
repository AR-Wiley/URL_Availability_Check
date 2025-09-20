
$url = @("https://www.example.com", 
         "https://www.google.com", 
         "https://www.yahoo.com")

$method = "Head"

 
 function Website_Monitor {

   param (
      [array]$url,
      [string]$method
    )

    $log_path = "C:\Users\User\Desktop\Audit Logs"
    $log_file = "C:\Users\User\Desktop\Audit Logs\Website_Log.txt"

    if (!(Test-Path -Path $log_path)) { New-Item -Path $log_path -ItemType Directory }
    if (!(Test-Path -Path $log_file)) { New-Item -Path $log_file -ItemType File }

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    forEach($i in $url){
        try {
           $response = Invoke-WebRequest -Uri $i -Method $method
           if($response.StatusCode -eq 200) {
                $message = "$timestamp ; $i ; Site is up; SiteCode: $response.StatusCode"
            } else {
                $message = "$timestamp ; $i ; Site is down; SiteCode: $response.StatusCode"
            } 
        } catch {
            $message = "$timestamp ; $i ; Site is down or unreachable; $($_.Exception.Message)"
        }

        Add-Content -Path $log_file -Value $message
    }
}

Website_Monitor -url $url -method $method

