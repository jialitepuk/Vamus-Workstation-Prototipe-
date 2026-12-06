# STITCH REPO RESTRUCTURE v2 (Option B)
Write-Host "=== STITCH REPO RESTRUCTURE v2 (Option B) ===" -ForegroundColor Green
Write-Host "Target: Match existing hrefs + order_new_order_1 as snake_case" -ForegroundColor Cyan
Write-Host "Repo path: $PWD" -ForegroundColor Cyan
Write-Host ""

# Mapping: folder lama -> { folder baru, file baru }
$folderMap = @{
    "home"                 = @{ folder = "home";              file = "Home.html" }
    "inventory"            = @{ folder = "inventory";         file = "Inventory.html" }
    "inventory_add_item"   = @{ folder = "inventory-add-item"; file = "InventoryAddItem.html" }
    "inventory_add_stock"  = @{ folder = "inventory-add-stock"; file = "InventoryAddStock.html" }
    "inventory_edit_item"  = @{ folder = "inventory-edit-item"; file = "InventoryEditItem.html" }
    "order"                = @{ folder = "order";             file = "Order.html" }
    "order_new_order"      = @{ folder = "order-new";         file = "NewOrder.html" }
    "order_new_order_1"    = @{ folder = "order_new_order_1"; file = "OrderNewOrder1.html" }
    "order_order_detail"   = @{ folder = "order-detail";      file = "OrderDetail.html" }
    "sign_in"              = @{ folder = "sign-in";           file = "SignIn.html" }
    "sign_up"              = @{ folder = "sign-up";           file = "SignUp.html" }
    "timeline"             = @{ folder = "timeline";          file = "Timeline.html" }
    "timeline_add_schedule" = @{ folder = "timeline-add";     file = "TimelineAddSchedule.html" }
    "timeline_edit_schedule" = @{ folder = "timeline-edit";   file = "TimelineEditSchedule.html" }
    "welcome_screen"       = @{ folder = "welcome";           file = "WelcomeScreen.html" }
}

# Check existing dirs
$dirs = Get-ChildItem -Directory | Where-Object { $folderMap.ContainsKey($_.Name) }
if ($dirs.Count -eq 0) {
    Write-Host "ERROR: Tidak ada folder Stitch di direktori ini." -ForegroundColor Red
    exit 1
}

Write-Host "Ditemukan folder:" -ForegroundColor Cyan
$dirs | ForEach-Object { Write-Host "  $_" }

$confirm = Read-Host "`nLanjutkan restructure? (y/N)"
if ($confirm -ne 'y' -and $confirm -ne 'Y') {
    Write-Host "Dibatalkan." -ForegroundColor Yellow
    exit 0
}

Write-Host "`n=== PROSES RENAME FOLDER & FILE ===" -ForegroundColor Green

# Step 1: Rename folders & files
foreach ($entry in $folderMap.GetEnumerator()) {
    $oldName = $entry.Key
    $newFolder = $entry.Value.folder
    $newFile = $entry.Value.file
    $oldPath = Join-Path $PWD $oldName
    $newPath = Join-Path $PWD $newFolder
    
    if (-not (Test-Path $oldPath)) {
        Write-Host "  WARNING: $oldName tidak ditemukan, skip" -ForegroundColor Yellow
        continue
    }
    
    if ($oldName -ne $newFolder) {
        Rename-Item -Path $oldPath -NewName $newFolder -Force
        Write-Host "  FOLDER: $oldName  ->  $newFolder" -ForegroundColor Cyan
    } else {
        Write-Host "  OK: $oldName (folder unchanged)" -ForegroundColor Gray
    }
    
    $codeFile = Join-Path $newPath "code.html"
    if (Test-Path $codeFile) {
        Rename-Item -Path $codeFile -NewName $newFile -Force
        Write-Host "  FILE: code.html  ->  $newFile" -ForegroundColor Cyan
    } else {
        Write-Host "  WARNING: code.html tidak ditemukan di $newFolder" -ForegroundColor Yellow
    }
}

# Step 2: Update href in order-new/NewOrder.html
Write-Host "`n=== UPDATE HREF DI order-new/NewOrder.html ===" -ForegroundColor Green

$orderNewFile = Join-Path $PWD "order-new" "NewOrder.html"
if (Test-Path $orderNewFile) {
    $content = Get-Content $orderNewFile -Raw -Encoding UTF8
    
    $oldHref = "../order-new-step2/NewOrderStep2.html"
    $newHref = "../order_new_order_1/OrderNewOrder1.html"
    
    if ($content.Contains($oldHref)) {
        $content = $content.Replace($oldHref, $newHref)
        Set-Content -Path $orderNewFile -Value $content -Encoding UTF8
        Write-Host "  UPDATED: $oldHref -> $newHref" -ForegroundColor Green
    } else {
        Write-Host "  WARNING: Old href not found" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ERROR: order-new/NewOrder.html not found!" -ForegroundColor Red
}

Write-Host "`n=== STRUKTUR FINAL ===" -ForegroundColor Green
Get-ChildItem -Directory | Sort-Object Name | ForEach-Object { 
    $htmls = Get-ChildItem -Path $_.FullName -Filter "*.html" | Sort-Object Name
    foreach ($h in $htmls) {
        Write-Host "  $($_.Name)/$($h.Name)"
    }
}

Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. git add -A"
Write-Host "  2. git commit -m 'Restructure: match href structure (kebab folders + PascalCase files, order_new_order_1 snake_case)'"
Write-Host "  3. git push"