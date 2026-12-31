@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
echo.
echo   UnHolY SaNctuaRy  /  English Patch v1.0.0  /  Online  /  18+
echo   Complete Ver. 1.02, 1.21 and 1.22  /  Automatic version detection
echo.
echo   English translation by ChatGPT
echo   Playtesting by Leonora's Debauchery
echo.
echo   Close the game first. Choose 1 for the recommended installation.
echo   Downloads verified patch data from GitHub when needed.
echo.
echo   [1] Install or update English text and subtitles
echo   [2] Install English text without subtitles
echo   [3] Fit fullscreen to 4:3 without cropping
echo   [4] Restore Japanese text and remove English subtitles
echo   [5] Restore the original EXE and its display settings
echo   [6] Exit
echo.
"%SystemRoot%\System32\choice.exe" /C 123456 /N /M "  Select 1-6: "
set "UHS_KEY=%errorlevel%"
if "%UHS_KEY%"=="6" goto done
set "UHS_MODE="
if "%UHS_KEY%"=="1" set "UHS_MODE=1"
if "%UHS_KEY%"=="2" set "UHS_MODE=6"
if "%UHS_KEY%"=="3" set "UHS_MODE=7"
if "%UHS_KEY%"=="4" set "UHS_MODE=4"
if "%UHS_KEY%"=="5" set "UHS_MODE=3"
if not defined UHS_MODE goto fail
if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" goto fail
"%SystemRoot%\System32\more.com" +42 < "%~f0" | "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command -
if errorlevel 1 goto fail
:done
popd
pause
exit /b 0
:fail
echo   Operation incomplete. Keep the original backups.
popd
pause
exit /b 1
$ErrorActionPreference = 'Stop'
function Digest($file) {
    $hash = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($file)
    try { return [BitConverter]::ToString($hash.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $stream.Dispose(); $hash.Dispose() }
}
function CheckFile($file,$expected) {
    if (![IO.File]::Exists($file)) {throw ('Missing file: '+[IO.Path]::GetFileName($file))}
    if (([IO.File]::GetAttributes($file) -band [IO.FileAttributes]::ReparsePoint) -ne 0) {throw 'Use regular game files.'}
    if ((Digest $file) -ne $expected) {throw ('Unexpected contents: '+[IO.Path]::GetFileName($file))}
}
function ReadPart($name,$expected) {
    $file=[IO.Path]::Combine($base,$name.Replace('/','\'))
    if ([IO.File]::Exists($file)) {
        CheckFile $file $expected
        $bytes=[IO.File]::ReadAllBytes($file)
    } else {
        Write-Host ('  Downloading '+$name+' from GitHub...')
        [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
        $client=New-Object Net.WebClient
        try { $bytes=$client.DownloadData('https://raw.githubusercontent.com/DebaucheryArcher/UnHolY-SaNctuaRy-Complete-Edition-English-Patch/main/UHS_EN/v1.0.0/'+$name) }
        catch {throw ('Could not download '+$name+'. Check your internet connection or use the offline ZIP.')}
        finally {$client.Dispose()}
    }
    $sha=[Security.Cryptography.SHA256]::Create()
    try { $actual=[BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','').ToLowerInvariant() }
    finally { $sha.Dispose() }
    if ($actual -ne $expected) {throw ('Verification failed for '+$name+'. No game files changed.')}
    return ,$bytes
}
function Piece($name) {
    return ,(ReadPart ($cfg.version+'/'+$name) $cfg.files.$name)
}
function Story {
    $file=[IO.Path]::Combine($base,'Story_EN.html')
    if ([IO.File]::Exists($file)) {CheckFile $file $meta.story; return}
    $bytes=ReadPart 'Story_EN.html' $meta.story
    [void][IO.Directory]::CreateDirectory($base)
    $temp=$file+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
    try {
        [IO.File]::WriteAllBytes($temp,$bytes)
        CheckFile $temp $meta.story
        [IO.File]::Move($temp,$file)
    } finally {if ([IO.File]::Exists($temp)) {[IO.File]::Delete($temp)}}
}
function ApplyRecords([byte[]]$buffer,[byte[]]$delta) {
    $pos = 0
    while ($pos -lt $delta.Length) {
        $at = [BitConverter]::ToInt32($delta,$pos)
        $len = [BitConverter]::ToInt32($delta,$pos+4)
        $pos += 8
        if ($at -lt 0 -or $len -le 0 -or ($at+$len) -gt $buffer.Length -or ($pos+$len) -gt $delta.Length) {throw 'Invalid patch offset.'}
        [Buffer]::BlockCopy($delta,$pos,$buffer,$at,$len)
        $pos += $len
    }
}
function RunPatch {
    $root = [IO.Directory]::GetCurrentDirectory()
    $mode = $env:UHS_MODE
    if ($mode -notin '1','3','4','6','7') { throw 'Invalid selection.' }
    $base = [IO.Path]::Combine($root,'UHS_EN','v1.0.0')
    foreach ($path in @([IO.Path]::Combine($root,'UHS_EN'),$base)) {
        if ([IO.Directory]::Exists($path) -and ([IO.File]::GetAttributes($path) -band [IO.FileAttributes]::ReparsePoint)) {throw 'Use a regular UHS_EN folder.'}
    }
    $meta = '{"exe":["500d369f41a3129c5482222405d5761295b1d7836521a816b07c24e8ad43c8c1","67a3f5843722afface09549995b6f506e71cf079ebceb2da1baa8b0b4cd7adb4","27941ed9cd7c9c9acf06dc5a3753a0fdc8809caf0b15c3e47a0d4b42d799b42a","3fd8334b46faa4ca9447c69bb84da5cf5433082881c96798deea8de3e3e46112"],"sound":"e7ef7e86a00a83a973500c1d59d5c9d3789369f99c29c08df0fa452500c74e17","versions":[{"version":"1.02","original":"511ba184151e69da81ed5d158eb09f6d7ac2a149f0c51a57f4cb45ff5b0e6b18","text":"ff1bed15f6dd0ccd9c3b64e67a2ccb60c61d6fda6a98e8d20aa9fad16926c54a","full":"eb817dec1e38a5a36e3f1a07c90de06d6185328f191468e50078232817639a2c","known":["511ba184151e69da81ed5d158eb09f6d7ac2a149f0c51a57f4cb45ff5b0e6b18","ff1bed15f6dd0ccd9c3b64e67a2ccb60c61d6fda6a98e8d20aa9fad16926c54a","eb817dec1e38a5a36e3f1a07c90de06d6185328f191468e50078232817639a2c","d741ac9417ee556fe78363b34ec2bb65fd17100c526b8ab493eead5f7315d801"],"cut":9967168,"extra":114688,"source":3478080,"target":10076480,"count":1612,"files":{"Text.dat":"b6f4bd70c2b366a7666cd457ae6fff4b70a11f0c2ee6ab7cebb48f2ebd233f69","Cue.dat":"a0e72828f4aa272a3354652533734e02efd47c049df8859c03cc3cab31e22197","Captions.dat":"ac619859f8601b253b2a2acdef1d282a4d60a516a062646d513d754bbc7c3135"}},{"version":"1.21","original":"d4b6d7f1adbac7449e3080387f56ce8587f3f6b4062aa8be994d3181b0597955","text":"7ee2d6786946932e2a30d51a0c2ccd7224e33034219636f7293268f4805c17a1","full":"f34304705e8d5e4cf338bfe218e09c30c889607827fd1a71225d13f765302fab","known":["d4b6d7f1adbac7449e3080387f56ce8587f3f6b4062aa8be994d3181b0597955","7ee2d6786946932e2a30d51a0c2ccd7224e33034219636f7293268f4805c17a1","f34304705e8d5e4cf338bfe218e09c30c889607827fd1a71225d13f765302fab","251100fbca9db4383f87956bf7a37365ba92f8e3ef973224b179b7b14d102735","2c6d9781f88bbe6637e20eb2368771d65bd6c6188ca702f747860bf0d58822a2","515f4f9f25ce9a83037dbf763bee5f85ed21ad7dcf170fda72828bc6eb5f86fa","f570a11ca38430448a9d3d649582446a01a83de2c8a9525dca52a6a22eecda30","3dd2d8767514837ff86d3448d68aaef5b16cc359c1f3a1a47a6fa1792faac784","260a04e22ea75384cbb385af9d9be3c9e7091eb6a0768390d3e15bb6de935413","c3d44ce3300ac89e5d790002a3c6eaf6c48775806749c0f703ce121dec444f83","80567988979fb4d24b7bee0cce41e1eaaefe006bbefe4333070b565414b76c48","95dfe45c54653f52d0bf827539204d191f480991a492e9e462a1e65f10bd5fd8","fefb829030024afdbee798e1292f97889df18bdea4d6ca1f7140a7d122a801b1","84cbc292705e456a8188f37eaa812c5130deb5ff65015a98f2a4106749f4fafc","9c8212fbde0e80cb309b0d70ae8206b4e05c7f7e249a16acf645eb29fa753f45","8b22f09ea53d221c891606bc9bf732e541d1f4fd0a31ab555798603f96820172","a237802798ae43ec1aeccc2024dadb7b3f7242975be080cfbacccfcb6a53e9e7","1fbb2163dfafcb8aa354e18b7b3951707ea1dc04b54f3bf0945b644ceaac9e03","84cb7d8b4f3f6d76a6ad008f6d07d230817646830d20fbe4a9a92df6dc7ed60b","b0421f01cd61f3f153e520aeaf4ba9ecf30cc9a9ba6a00a854723f7cb69a0d23","7bb76ddc0830e3d2013c2b8ebda0214c4e2e511b3089010fc94dcc0aee039ccb","c129ec60be9a0a8710e26cc362647d8fe74e3985ee21e6333955e16f1c9a317d","3218382cc7a99faf47ef798d499e4660697d169e30d72c04388289e697ec3dde","b96aabed78dadb2301d3c789dbd1423fff3fcc18ceeb55d6f498054dfef708f0"],"cut":11506496,"extra":0,"source":3478080,"target":11615808,"count":1612,"files":{"Text.dat":"603757faf5fabde384a1a099364a030ddbc4c23082bbbe72ed864ad5d2771a31","Cue.dat":"914f1a97f5ae4d1826bf1c2aa8b338c4d57575a00ef5021107ae10592c7a136e","Captions.dat":"ac619859f8601b253b2a2acdef1d282a4d60a516a062646d513d754bbc7c3135"}},{"version":"1.22","original":"941c123c816bbe0d16473e398dbef7c7bf0685e4728d335115a6d8d9ab83ffb7","text":"2f8d1f2e59261e30e2c63ab909465f4240d70aa42d6c74159c21df7fe943856e","full":"e02cd085eea127fb2917825b8da2d5748170dd056ae263d51825f555fc37516e","known":["941c123c816bbe0d16473e398dbef7c7bf0685e4728d335115a6d8d9ab83ffb7","2f8d1f2e59261e30e2c63ab909465f4240d70aa42d6c74159c21df7fe943856e","e02cd085eea127fb2917825b8da2d5748170dd056ae263d51825f555fc37516e"],"cut":11503472,"extra":0,"source":3478080,"target":11612784,"count":1612,"files":{"Text.dat":"15f5b9afe8a3900e09e1bb77adc94df9cbdcd0aa9ca5ab6295fa27be33715de8","Cue.dat":"bef2b241f92fd2d5a322bcd5fb5d4175bf7ba1de801aee094b725871c11aefc8","Captions.dat":"ac619859f8601b253b2a2acdef1d282a4d60a516a062646d513d754bbc7c3135"}}],"story":"62fb6bf324cbe9a8b45cb906da8df7eb885e496af549e535647506b3f70b3970"}' | ConvertFrom-Json
    Write-Host '  Checking the game version...'
    $games = @([IO.Directory]::GetFiles($root,'*.actbin') | Where-Object { [IO.Path]::GetExtension($_) -eq '.actbin' })
    if ($games.Count -ne 1) {throw 'Place the installer next to exactly one game .actbin file.'}
    $game = $games[0]
    if ([IO.File]::GetAttributes($game) -band [IO.FileAttributes]::ReparsePoint) {throw 'Use regular game files.'}
    $gameHash = Digest $game
    $found = @($meta.versions | Where-Object { $gameHash -in $_.known })
    if ($found.Count -ne 1) {throw 'Unsupported or modified game data. Supported versions: 1.02, 1.21 and 1.22. No changes made.'}
    $cfg = $found[0]
    $dir = [IO.Path]::Combine($base,$cfg.version)
    if ([IO.Directory]::Exists($dir) -and ([IO.File]::GetAttributes($dir) -band [IO.FileAttributes]::ReparsePoint)) {throw 'Use a regular version folder.'}
    Write-Host ('  Detected UnHolY SaNctuaRy Complete Ver. '+$cfg.version)
    $exe = [IO.Path]::ChangeExtension($game,'.exe')
    if (![IO.File]::Exists($exe)) {throw 'The matching game EXE was not found.'}
    foreach ($path in @($game,$exe)) {
        if ([IO.File]::GetAttributes($path) -band [IO.FileAttributes]::ReparsePoint) {throw 'Use regular game files.'}
        try {$lock=[IO.File]::Open($path,'Open','Read','None');$lock.Dispose()}
        catch {throw 'Close the game and any other program using its files, then try again.'}
    }
    $exeHash = Digest $exe
    if ($exeHash -notin $meta.exe) {throw 'Unrecognized game EXE. No changes made.'}
    if ($mode -in '1','6') {
        $sound = [IO.Path]::ChangeExtension($game,'.actstr')
        if (![IO.File]::Exists($sound)) {throw 'Missing matching .actstr file. Keep all game files together with the same base name.'}
        CheckFile $sound $meta.sound
    }
    $restore = $mode -in '3','4'
    $ui = $mode -in '1','4','6'
    if ($ui) {
        $file=$game; $now=$gameHash; $original=$cfg.original; $goal=$cfg.full
        if ($mode -eq '6') {$goal=$cfg.text}
    } else {
        $file=$exe; $now=$exeHash; $original=$meta.exe[0]
        $goal=$meta.exe[2]
        if ($now -in $meta.exe[1],$meta.exe[3]) {$goal=$meta.exe[3]}
    }
    if ($restore) {$goal=$original}
    $backup=$file+'.before-UHS-UI.bak'
    CheckFile $file $now
    if ($now -ne $original -and ![IO.File]::Exists($backup)) {throw 'Original backup missing. Restore your original Japanese copy and try again.'}
    if ($now -ne $original -or [IO.File]::Exists($backup)) {CheckFile $backup $original}
    if ($now -eq $goal) {
        if ($mode -in '1','6') {Story}
        Write-Host '  Already in the selected state. Files verified.'
        return
    }
    if ($now -eq $original -or $mode -eq '7') {$src=$file} else {$src=$backup}
    $tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
    try {
        $data=[IO.File]::ReadAllBytes($src)
        if ($restore) {Write-Host '  Restoring original files...'}
        elseif ($ui) {
            Write-Host ('  Installing the English translation for '+$cfg.version+'...')
            ApplyRecords $data (Piece 'Text.dat')
            if ($mode -eq '1') {
                $atlas=Piece 'Captions.dat'
                $out=[byte[]]::new($data.Length+$cfg.extra+$atlas.Length)
                [Buffer]::BlockCopy($data,0,$out,0,$cfg.cut)
                [Buffer]::BlockCopy($data,$cfg.cut,$out,($cfg.cut+$cfg.extra),($data.Length-$cfg.cut-48))
                [Buffer]::BlockCopy($atlas,0,$out,($out.Length-48-$atlas.Length),$atlas.Length)
                [Buffer]::BlockCopy($data,($data.Length-48),$out,($out.Length-48),48)
                if ($cfg.extra -gt 0) {[Buffer]::BlockCopy($data,$cfg.source,$out,$cfg.target,$cfg.count)}
                ApplyRecords $out (Piece 'Cue.dat')
                $data=$out
            }
        } else {
            Write-Host '  Applying 4:3 fullscreen...'
            [Buffer]::BlockCopy([byte[]](193,225,2,141,20,82,144,144,144,144,144,144),0,$data,20474,12)
        }
        $stream=[IO.File]::Open($tmp,'CreateNew','Write','None')
        try {$stream.Write($data,0,$data.Length);$stream.Flush($true)} finally {$stream.Dispose()}
        CheckFile $tmp $goal
        if ($mode -in '1','6') {Story}
        CheckFile $file $now
        if (![IO.File]::Exists($backup)) {[IO.File]::Copy($file,$backup,$false)}
        CheckFile $backup $original
        [IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value)
        CheckFile $file $goal
        if ($mode -in '1','6') {Write-Host ('  English patch installed and verified for '+$cfg.version+'.')}
        else {Write-Host '  Done. Changes verified.'}
    } finally {if ([IO.File]::Exists($tmp)) {[IO.File]::Delete($tmp)}}
}

try {RunPatch;exit 0} catch {Write-Host ('  ERROR: '+$_.Exception.Message);exit 1}

