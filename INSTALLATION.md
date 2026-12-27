# Install the beta on Windows

Use MetaTrader 5 desktop with MetaEditor and a **demo account**. Keep private EAs and earlier installations separate. No installer, DLL, web permission or automated trading permission is needed.

## Choose a package

The smaller `-MT5.zip` contains a versioned folder with the EA sources, license and version. Extract that entire folder under **MQL5 → Experts** and continue at step 4. The full project archive includes tests, documentation, screenshots and repository templates. For the full package use all steps below.

If a checksums file accompanies the archive, compare its matching entry with `Get-FileHash -Algorithm SHA256 -LiteralPath '.\your-archive.zip'` in PowerShell before extraction.

## Copy and compile

1. Extract the source ZIP. If using Git, use the development checkout. The project root contains `RiskManager.mq5` and `VERSION`.
2. In the intended MT5 instance select **File → Open Data Folder**. Open **MQL5 → Experts**. Create `RiskManagerBeta2`. Do not replace an existing folder.
3. Copy the entry file, math header and entire local Include directory exactly as below. Leave tests, documents, Git metadata and images outside the terminal.

```text
MQL5/
  Experts/
    RiskManagerBeta2/
      RiskManager.mq5
      RiskMath.mqh
      Include/
        AccountMonitor.mqh       AlertManager.mqh
        Dashboard.mqh            DrawdownManager.mqh
        Languages.mqh            MarketMonitor.mqh
        ReportExporter.mqh       RiskCalculator.mqh
        Settings.mqh             Statistics.mqh
```

4. Press **F4** in MT5. In MetaEditor choose **File → Open**, select the copied `RiskManager.mq5` and press **F7**. Confirm **0 errors, 0 warnings** in the Errors tab and a new `RiskManager.ex5` beside the source. Stop and record any diagnostics with private paths removed.
5. In MT5 open **Navigator** with Ctrl+N, right-click Expert Advisors and select **Refresh**. Open a fresh demo chart. One EA can displace another on the same chart.
6. Attach the new EA, leave Algo Trading disabled for it and accept the defaults. The stop prompt is expected. Wait for a current tick and compare the displayed equity and currency with the terminal.
7. With the chart focused press **F7** for saved EA inputs. Use your own demo symbol's price increment and minimum distance. Start with the [demo checklist](TESTING.md).

## Typical problems

| Symptom | Check |
| --- | --- |
| Include missing | Keep `Include` adjacent to the entry file and `RiskMath.mqh` in the parent alongside that file. Copy the complete directory again. |
| EA absent | Verify the running terminal's data folder and the EX5 timestamp, then refresh Navigator. |
| Invalid inputs | Use nonnegative costs and limits, an age of at least one second and at most six distinct watch symbols excluding the chart. No trailing commas. |
| Panel clipped | Enlarge the chart. A 560 × 518 logical pixel panel scales with available space. Prefer at least 600 × 560 at 100% or 900 × 840 at 150%. Below about 350 × 325 physical pixels it can clip. Install Windows Indic fonts for Nirmala UI. |
| Grip stopped moving | Select the teal square by clicking or double-clicking per terminal settings, then drag it. Release to reposition. |
| Stale or unavailable quote | Check connection, clock and the exact symbol in Market Watch. Some conversions need additional market data. |
| Missing history or drawdown | Wait for history synchronization. Check disk permissions, local state and the [funding rules](docs/USER_MANUAL.md). A shortened history or changed first deal can block the saved peak. |
| CSV failed | Use a connected demo with available history. Check write permission and free space in the terminal's Files folder. |
| Wrong default values after upgrade | Choose Reset in EA properties and re-enter settings manually. Old chart templates can retain different inputs. |

## Upgrade or roll back

Remove the EA from the chart before switching versions. Keep the previous build, presets and data in their original folders. Beta.1 session peaks have no persisted state to import. Beta.2 creates a terminal-local peak file. Unloading removes only this instance's panel. Reports and state remain under **File → Open Data Folder → MQL5 → Files**. Do not commit or share them.

To roll back, attach the previous EA to a fresh chart and confirm its inputs. Delete only a verified obsolete installation after backing up your own files. See [testing](TESTING.md) for command-line compilation.
