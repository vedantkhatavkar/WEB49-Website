@echo off
echo Stop the Web49 server before opening or editing its active Excel workbook.
echo Never share or commit customer account records.
if exist "%LOCALAPPDATA%\Web49\data" (
  start "" "%LOCALAPPDATA%\Web49\data"
) else (
  echo Run START WEB49 first to initialize the private data folder.
  pause
)
