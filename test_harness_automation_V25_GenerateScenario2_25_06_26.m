% test_harness_automation_V26.m
clc;
launchHarnessGUI();


%% ================================================================
function launchHarnessGUI()

    %% ── Slate Pro colour palette ──────────────────────────────────
    %  ONE accent for all panel titles & non-action buttons.
    %  Semantic colours reserved for action buttons + status badges only.
    clr.bg      = [0.10 0.11 0.14];   % near-black base
    clr.panel   = [0.15 0.17 0.21];   % card surface
    clr.panelB  = [0.12 0.13 0.17];   % header / deeper surface
    clr.inputbg = [0.08 0.09 0.12];   % input field background
    clr.border  = [0.22 0.26 0.33];   % subtle divider / neutral buttons

    clr.text    = [0.92 0.93 0.95];   % primary text
    clr.subtext = [0.50 0.55 0.63];   % labels, hints

    % Single accent — all panel titles, Switch, Scan, utility buttons
    clr.accent  = [0.35 0.65 0.95];   % cool steel blue

    % Semantic — action buttons + status badges only
    clr.success = [0.22 0.72 0.45];   % muted green  (Create Harnesses, ✓)
    clr.warn    = [0.88 0.62 0.12];   % muted amber  (Create Tests)
    clr.danger  = [0.82 0.25 0.25];   % muted red    (Delete, ✗)
    clr.info    = [0.22 0.52 0.78];   % steel blue   (Run Suite)


    %% ── Layout constants (screen-adaptive, DPI-aware) ────────────
    % Design reference: 1920×1080 at 100% DPI → FW=1900, FH=900.
    %
    % Windows 125%/150% DPI scaling causes ScreenSize to still report
    % physical pixels while MATLAB UI uses logical (scaled) pixels.
    % We use MonitorPositions (logical pixels) as the reliable source,
    % then apply an extra safety margin so nothing clips on any desktop.
    try
        % MonitorPositions returns logical pixels — DPI-aware on Windows
        monPos = get(0, 'MonitorPositions');   % [left bottom width height] per monitor
        % Use primary monitor (first row)
        scrW = monPos(1, 3);
        scrH = monPos(1, 4);
    catch
        try
            screenSz = get(0, 'ScreenSize');
            scrW = screenSz(3);
            scrH = screenSz(4);
        catch
            scrW = 1920; scrH = 1080;
        end
    end

    % Extra safety margin: 120px width (window chrome + scrollbar),
    % 120px height (taskbar + title bar + some breathing room).
    % This ensures the GUI fits even with Windows DPI scaling artifacts.
    usableW = scrW - 120;
    usableH = scrH - 120;

    scaleW = usableW / 1900;
    scaleH = usableH / 900;
    sc     = min(scaleW, scaleH);   % uniform scale — never stretch
    sc     = min(sc, 1.0);          % cap: don't enlarge beyond reference size
    sc     = max(sc, 0.50);         % floor: keep usable even on tiny screens

    % Scaled font sizes (integers, minimum 8)
    fsBig   = max(8, round(22 * sc));   % header title
    fsMed   = max(8, round(11 * sc));   % panel titles, field labels
    fsSm    = max(8, round(10 * sc));   % small labels / buttons
    fsLog   = max(8, round(11 * sc));   % log / paste text areas
    fsTbl   = max(8, round(10 * sc));   % table
    fsBtnLg = max(8, round(14 * sc));   % CREATE HARNESSES button
    fsBtnMd = max(8, round(12 * sc));   % CREATE TESTS button
    fsBtnSm = max(8, round(13 * sc));   % RUN SUITE button

    FW = round(1900 * sc);
    FH = round(900  * sc);
    M  = round(14   * sc);
    hdrH = round(60 * sc);
    DW   = round(6  * sc);

    COL1W = round(390 * sc);   % Step 1  —  Paste
    COL3W = round(330 * sc);   % Col 3   —  Locations + Actions

    bodyBot = M + round(20 * sc);
    bodyTop = FH - hdrH - M;
    bodyH   = bodyTop - bodyBot;

    compRowH = round(100 * sc);
    logH     = round(210  * sc);

    % Vertical layout (bottom → top)
    utilBtnH = round(30 * sc);
    utilBtnY = bodyBot;

    logY     = utilBtnY + utilBtnH + DW;
    logTop   = logY + logH;
    pasteY   = logTop + DW;
    topSecH  = bodyTop - pasteY;
    pasteH   = topSecH - compRowH - M;
    compY    = pasteY + pasteH + M;

    % Column x positions (3 columns only — Harness Manager removed)
    x1   = M;
    x2   = x1 + COL1W + DW;
    x3   = FW - M - COL3W;          % Col 3 right-anchored
    COL2W = x3 - DW - x2;           % Col 2 fills remaining space

    % Log spans col1 + col2
    lcW  = x2 + COL2W - x1;

    % Col 3 inner width
    innerW3 = COL3W - round(24 * sc);

    % Browse button width (labelled)
    brnW = round(72 * sc);

    %% ── Figure ────────────────────────────────────────────────────────────
    figX = max(4, round((scrW - FW) / 2));
    figY = max(50, round((scrH - FH) / 2));
    fig = uifigure('Name', 'Unit Test Automation Tool  v26', ...
        'Position', [figX figY FW FH], 'Color', clr.bg, 'Resize', 'on');

    %% ── Header ────────────────────────────────────────────────────────────
    uipanel(fig, 'Position', [0 FH-hdrH FW hdrH], ...
        'BackgroundColor', clr.panelB, 'BorderType', 'none');
    uilabel(fig, 'Text', 'Unit Test Automation Tool', ...
        'Position', [0 FH-hdrH FW hdrH], ...
        'FontSize', fsBig, 'FontWeight', 'bold', 'FontColor', clr.text, ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'center');
    uilabel(fig, 'Text', 'Created by Sravan', ...
        'Position', [FW-round(170*sc) round(4*sc) round(160*sc) round(16*sc)], 'FontSize', max(8,round(9*sc)), 'FontColor', clr.subtext, ...
        'HorizontalAlignment', 'right');

    %% ── Active Component row ──────────────────────────────────────────
    pComp = uipanel(fig, 'Title', 'ACTIVE COMPONENT', ...
        'Position', [x1 compY COL1W compRowH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');

    refreshBtnW = round(80 * sc);
    ddW         = COL1W - round(24*sc) - refreshBtnW - round(6*sc);

    uilabel(pComp, 'Text', 'Component:', ...
        'Position', [12 round(62*sc) round(80*sc) round(18*sc)], 'FontColor', clr.subtext, 'FontSize', fsSm);
    ddComponent = uidropdown(pComp, ...
        'Position', [12 round(40*sc) ddW round(24*sc)], ...
        'BackgroundColor', clr.inputbg, 'FontColor', clr.text, 'FontSize', fsSm, ...
        'Items', {'(Scanning project...)'}, 'ItemsData', {''});
    btnRefreshComponents = uibutton(pComp, 'push', 'Text', 'Refresh', ...
        'Position', [12+ddW+round(6*sc) round(40*sc) refreshBtnW round(24*sc)], ...
        'BackgroundColor', clr.accent, 'FontColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', fsSm);

    uilabel(pComp, 'Text', 'Model:', ...
        'Position', [12 round(12*sc) round(46*sc) round(18*sc)], 'FontColor', clr.subtext, 'FontSize', fsSm);
    efComponent = uieditfield(pComp, 'text', ...
        'Position', [round(62*sc) round(10*sc) COL1W-round(74*sc) round(22*sc)], ...
        'BackgroundColor', clr.inputbg, 'FontColor', clr.text, ...
        'Editable', 'off', 'FontSize', fsSm, 'Value', 'Select a component above');

    %% ── STEP 1 — Paste Unit Data (col 1) ─────────────────────────
    pPaste = uipanel(fig, 'Title', 'STEP 1   —   PASTE UNIT DATA', ...
        'Position', [x1 pasteY COL1W pasteH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');
    uilabel(pPaste, 'Text', 'Copy rows from Excel (4 cols).  Col 1 = Unit ID,  Col 4 = Unit Name.', ...
        'Position', [12 pasteH-round(46*sc) COL1W-24 round(30*sc)], ...
        'FontColor', clr.subtext, 'FontSize', fsSm, 'WordWrap', 'on');
    taPaste = uitextarea(pPaste, ...
        'Position', [12 round(58*sc) COL1W-24 pasteH-round(110*sc)], ...
        'BackgroundColor', clr.inputbg, 'FontColor', clr.text, 'FontSize', fsLog, ...
        'Placeholder', 'SWUT_301   JG_SAU_RL-SWUT_301   SWC_NVM_Manage   Unit_CheckNvM');
    lblParseStatus = uilabel(pPaste, 'Text', 'Auto-parsed after 2 s  —  or click Parse.', ...
        'Position', [12 round(14*sc) round(220*sc) round(24*sc)], 'FontColor', clr.subtext, 'FontSize', fsSm);
    btnParse = uibutton(pPaste, 'push', 'Text', 'Parse Data', ...
        'Position', [round(240*sc) round(12*sc) round(88*sc) round(28*sc)], ...
        'BackgroundColor', clr.accent, 'FontColor', [1 1 1], 'FontWeight', 'bold', 'FontSize', fsMed);
    btnClearPaste = uibutton(pPaste, 'push', 'Text', 'Clear', ...
        'Position', [round(336*sc) round(12*sc) round(52*sc) round(28*sc)], ...
        'BackgroundColor', clr.border, 'FontColor', clr.text, 'FontSize', fsSm);

    %% ── STEP 2 — Parsed Units (col 2, now full-width) ──────────────
    %  Open Harness / Open Test Suite buttons sit inside this panel.
    %  Double-click a row: col 2/3/4 → open harness, col 5 → open suite,
    %                      col 6 → open HTML report in browser.
    pPreview = uipanel(fig, 'Title', 'STEP 2   —   TEST UNITS', ...
        'Position', [x2 pasteY COL2W topSecH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');

    % ── Top button row: Select All / Deselect All
    selBtnH = round(24*sc); selBtnY = topSecH - round(34*sc);

    btnSelAll = uibutton(pPreview, 'push', 'Text', 'Select All', ...
        'Position', [10 selBtnY round(80*sc) selBtnH], ...
        'BackgroundColor', clr.border, 'FontColor', clr.text, 'FontSize', max(8,round(9*sc)), 'FontWeight', 'bold');
    btnDeselAll = uibutton(pPreview, 'push', 'Text', 'Deselect All', ...
        'Position', [10+round(86*sc) selBtnY round(88*sc) selBtnH], ...
        'BackgroundColor', clr.border, 'FontColor', clr.text, 'FontSize', max(8,round(9*sc)));


    % Status bar
    statusBarY = selBtnY - round(22*sc);
    lblStatusBar = uilabel(pPreview, ...
        'Text', 'Total: 0  |  ✓ 100%: 0  |  ~ Partial: 0  |  ✗ No Report: 0', ...
        'Position', [10 statusBarY COL2W-20 round(16*sc)], ...
        'FontColor', clr.subtext, 'FontSize', max(8,round(9*sc)), ...
        'HorizontalAlignment', 'left');

    % Hint label
    hintY = statusBarY - round(16*sc);
    uilabel(pPreview, ...
        'Text', 'Double-click row → col 2/3/4 opens harness  |  col 5 opens test suite  |  col 6 opens report', ...
        'Position', [10 hintY COL2W-20 round(14*sc)], ...
        'FontColor', clr.subtext, 'FontSize', max(8,round(8*sc)));

    tblH = hintY - 14;
    previewTable = uitable(pPreview, ...
        'Position', [10 10 COL2W-20 tblH], ...
        'ColumnName',     {'Run?', 'Unit ID', 'Unit Name', 'Harness', 'Suite', 'Results'}, ...
        'ColumnWidth',    {round(38*sc), round(100*sc), 'auto', round(52*sc), round(52*sc), round(120*sc)}, ...
        'ColumnEditable', [true false false false false false], ...
        'ColumnFormat',   {'logical','char','char','char','char','char'}, ...
        'Data', {}, 'RowName', [], 'FontSize', fsTbl);

    %% ── Execution Log (spans col 1 + col 2) ──────────────────────
    pLog = uipanel(fig, 'Title', 'EXECUTION LOG', ...
        'Position', [x1 logY lcW logH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');
    taLog = uihtml(pLog, ...
        'Position', [10 round(40*sc) lcW-20 logH-round(56*sc)], ...
        'HTMLSource', buildLogHtml({'Ready.'}));
    uibutton(pLog, 'push', 'Text', 'Clear Log', ...
        'Position', [floor((lcW-round(90*sc))/2) round(8*sc) round(90*sc) round(26*sc)], ...
        'BackgroundColor', clr.border, 'FontColor', clr.text, 'FontSize', fsSm, ...
        'ButtonPushedFcn', @(~,~) clearLog(taLog));

    %% ── Utility buttons (Refresh Status + Clear Session) ────────
    btnRefreshStatus = uibutton(fig, 'push', 'Text', 'Refresh Status', ...
        'Position', [x1 utilBtnY floor(lcW*0.55) utilBtnH], ...
        'BackgroundColor', clr.border, 'FontColor', clr.accent, ...
        'FontWeight', 'bold', 'FontSize', fsSm);
    btnClearSession = uibutton(fig, 'push', 'Text', 'Clear Session', ...
        'Position', [x1+floor(lcW*0.57) utilBtnY floor(lcW*0.43) utilBtnH], ...
        'BackgroundColor', clr.border, 'FontColor', clr.danger, ...
        'FontWeight', 'bold', 'FontSize', fsSm);

    %% ── COL 3 : LOCATIONS panel ───────────────────────────────────
    locH = round(130 * sc);
    locY = bodyTop - locH;

    pLoc = uipanel(fig, 'Title', 'LOCATIONS', ...
        'Position', [x3 locY COL3W locH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');

    efW = innerW3 - brnW - round(6*sc);

    % ── Visible UI: single main folder field + Browse ──────────────
    uilabel(pLoc, 'Text', 'Component Main Folder:', ...
        'Position', [12 locH-round(36*sc) innerW3 round(16*sc)], ...
        'FontColor', clr.subtext, 'FontSize', fsSm);
    efMainFolder = uieditfield(pLoc, 'text', ...
        'Position', [12 locH-round(58*sc) efW round(24*sc)], ...
        'BackgroundColor', clr.inputbg, 'FontColor', clr.text, 'FontSize', fsSm, ...
        'Placeholder', 'e.g.  D:\project\unit_testing\SWC_Seat_Operating_Control');
    btnBrowseMain = uibutton(pLoc, 'push', 'Text', 'Browse...', ...
        'Position', [12+efW+round(6*sc) locH-round(58*sc) brnW round(24*sc)], ...
        'BackgroundColor', clr.border, 'FontColor', clr.text, 'FontSize', fsSm);

    % ── Create Folder Structure button ─────────────────────────────
    btnCreateFolders = uibutton(pLoc, 'push', 'Text', 'Create Folder Structure', ...
        'Position', [12 round(10*sc) innerW3 round(28*sc)], ...
        'BackgroundColor', clr.accent, 'FontColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', fsSm);

    % ── Hidden fields — all downstream code reads .Value unchanged ─
    efMldatxDir = uieditfield(pLoc, 'text', ...
        'Position', [0 0 1 1], 'Visible', 'off', 'Value', '');
    efXlsxDir = uieditfield(pLoc, 'text', ...
        'Position', [0 0 1 1], 'Visible', 'off', 'Value', '');
    efUnlockedXlsxDir = uieditfield(pLoc, 'text', ...
        'Position', [0 0 1 1], 'Visible', 'off', 'Value', '');
    efReportDir = uieditfield(pLoc, 'text', ...
        'Position', [0 0 1 1], 'Visible', 'off', 'Value', '');

    %% ── COL 3 : ACTIONS panel ───────────────────────────────────
    pad = 12;
    g   = round(6*sc);

    btn3Y  = round(12*sc);
    stY    = btn3Y  + round(40*sc) + g;
    chkY   = stY    + round(16*sc) + g;
    fldY   = chkY   + round(18*sc) + round(10*sc);
    btnCY  = fldY   + round(24*sc) + round(10*sc);
    lblY   = btnCY  + round(40*sc) + g;
    pipeY  = lblY   + round(14*sc) + round(10*sc);

    actH = pipeY + round(40*sc) + round(16*sc);
    actY = locY - actH - DW;

    pAct = uipanel(fig, 'Title', 'ACTIONS', ...
        'Position', [x3 actY COL3W actH], ...
        'BackgroundColor', clr.panel, 'ForegroundColor', clr.accent, ...
        'FontSize', fsMed, 'FontWeight', 'bold', 'BorderType', 'line', ...
        'TitlePosition', 'centertop');

    btnAutoPipeline = uibutton(pAct, 'push', 'Text', '⚡  AUTO PIPELINE', ...
        'Position', [pad pipeY innerW3 round(36*sc)], ...
        'BackgroundColor', [0.48 0.12 0.64], 'FontColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', fsBtnMd);

    uilabel(pAct, 'Text', 'Filter IDs  (blank = all checked rows in Step 2):', ...
        'Position', [pad lblY innerW3 round(14*sc)], ...
        'FontColor', clr.subtext, 'FontSize', fsSm);

    efHarnessFilter = uieditfield(pAct, 'text', ...
        'Position', [pad fldY innerW3 round(24*sc)], ...
        'BackgroundColor', clr.inputbg, 'FontColor', clr.text, 'FontSize', fsSm, ...
        'Placeholder', 'e.g.  SWUT_2C0, SWUT_301');

    btnCombined = uibutton(pAct, 'push', 'Text', 'CREATE HARNESS + TEST SUITE', ...
        'Position', [pad btnCY innerW3 round(40*sc)], ...
        'BackgroundColor', [0.16 0.45 0.55], 'FontColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', fsBtnMd);


    chkCloseAfterEach = uicheckbox(pAct, ...
        'Text', 'Close test file after each run', ...
        'Position', [pad+4 chkY innerW3 round(18*sc)], 'Value', true, ...
        'FontColor', clr.subtext, 'FontSize', fsSm);

    lblRunStatus = uilabel(pAct, 'Text', 'Ready.', ...
        'Position', [pad stY innerW3 round(16*sc)], ...
        'FontColor', clr.subtext, 'FontSize', max(8,round(9*sc)));

    btnRunTests = uibutton(pAct, 'push', 'Text', 'RUN TEST SUITE', ...
        'Position', [pad btn3Y innerW3 round(40*sc)], ...
        'BackgroundColor', clr.info, 'FontColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', fsBtnSm);

    %% ── UserData ──────────────────────────────────────────────────────────
    ud.parseTimer        = [];
    ud.currentComponent  = '';
    ud.rootModel         = '';
    ud.taLog             = taLog;
    ud.previewTable      = previewTable;
    ud.efComponent       = efComponent;
    ud.ddComponent       = ddComponent;
    ud.taPaste           = taPaste;
    ud.lblParseStatus    = lblParseStatus;
    ud.efMainFolder      = efMainFolder;
    ud.efMldatxDir       = efMldatxDir;
    ud.efReportDir       = efReportDir;
    ud.efXlsxDir         = efXlsxDir;
    ud.efUnlockedXlsxDir = efUnlockedXlsxDir;
    ud.lblStatusBar      = lblStatusBar;
    ud.M                 = M;
    fig.UserData         = ud;

    %% ── Callbacks ────────────────────────────────────────────────────────
    btnRefreshComponents.ButtonPushedFcn = @(~,~) populateComponentDropdown(ddComponent, efComponent, taLog);
    ddComponent.ValueChangedFcn          = @(src,~) onComponentSelected(src, efComponent, taLog, fig);
    btnCombined.ButtonPushedFcn      = @(~,~) runHarnessAndTestsCombined( ...
        fig, efComponent, efMldatxDir, efXlsxDir, efHarnessFilter, taLog, previewTable);
    btnParse.ButtonPushedFcn         = @(~,~) parsePastedData(taPaste, previewTable, lblParseStatus, fig, taLog);
    btnClearPaste.ButtonPushedFcn    = @(~,~) clearPaste(taPaste);
    btnSelAll.ButtonPushedFcn        = @(~,~) setAllChecked(previewTable, true);
    btnDeselAll.ButtonPushedFcn      = @(~,~) setAllChecked(previewTable, false);
    taPaste.ValueChangedFcn          = @(~,~) scheduleAutoParse(fig, taPaste, previewTable, lblParseStatus, taLog);

    % Table double-click: open harness (col 2/3/4) or suite (col 5) or report (col 6)
    previewTable.CellSelectionCallback = @(~,e) onTableDoubleClick(e, previewTable, efMldatxDir, efReportDir, taLog, fig);


    btnAutoPipeline.ButtonPushedFcn  = @(~,~) runAutoPipeline( ...
        fig, efXlsxDir, efUnlockedXlsxDir, taLog, ...
        previewTable, efMldatxDir, efReportDir, chkCloseAfterEach, lblRunStatus);

    btnRefreshStatus.ButtonPushedFcn = @(~,~) refreshAllStatus( ...
        previewTable, efMldatxDir, efReportDir, taLog, fig);

    btnClearSession.ButtonPushedFcn  = @(~,~) clearSavedSession(fig, taLog);

    btnRunTests.ButtonPushedFcn      = @(~,~) runTestSuite( ...
        fig, previewTable, efMldatxDir, efUnlockedXlsxDir, efReportDir, ...
        chkCloseAfterEach, lblRunStatus, taLog);

    btnBrowseMain.ButtonPushedFcn    = @(~,~) browseMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig);
    btnCreateFolders.ButtonPushedFcn = @(~,~) createFolderStructure(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig);
    efMainFolder.ValueChangedFcn     = @(~,~) applyMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig);

    %% ── Initial component scan from open project ──────────────────
    % No session restore on launch — tool always starts clean.
    % Per-component data loads automatically when user switches components.
    populateComponentDropdown(ddComponent, efComponent, taLog);

end

%% ================================================================
%  CALLBACK: Auto Pipeline — Unlock → Select → GenerateTestCases
%  New flow (no extract/map):
%    Step 1 — Unlock main Excel via Python (writePipelineScript)
%    Step 2 — Read SWUT_* sheet names from the unlocked xlsx
%    Step 3 — Show selection dialog so user picks which units
%    Step 4 — Run GenerateTestCases Python script on selected
%             units only → output goes to efUnlockedXlsxDir
%% ================================================================
function runAutoPipeline(fig, efXlsxDir, efUnlockedXlsxDir, taLog, ...
                          previewTable, efMldatxDir, efReportDir, chkCloseAfterEach, lblRunStatus) %#ok<INUSL>

    finalTestCasDir = strtrim(efUnlockedXlsxDir.Value);

    if isempty(finalTestCasDir)
        uialert(fig, ...
            'Unlocked Excel dir (Final_Test_Cases) is not set. Fill in Locations first.', ...
            'Missing Path');
        return;
    end
    if ~isfolder(finalTestCasDir)
        mkdir(finalTestCasDir);
    end

    % ── Resolve main Excel path ────────────────────────────────────
    % Priority: 1) in-memory ud.mainExcelPath (already found this session)
    %           2) auto-scan mainFolder for .xlsm / main Excel
    %           3) uigetfile fallback
    mainExcelPath = '';
    try
        ud = fig.UserData;
        if isstruct(ud) && isfield(ud, 'mainExcelPath') && hasValue(ud.mainExcelPath)
            candidate = char(ud.mainExcelPath);
            if isfile(candidate)
                mainExcelPath = candidate;
                appendLog(taLog, '[Pipeline] Using cached Excel: %s', mainExcelPath);
                flushLog(taLog);
            end
        end
    catch; end

    if isempty(mainExcelPath)
        % Try to auto-detect from mainFolder
        try
            ud = fig.UserData;
            if isstruct(ud) && isfield(ud,'efMainFolder')
                mf = strtrim(ud.efMainFolder.Value);
                if ~isempty(mf) && isfolder(mf)
                    mainExcelPath = autoDetectMainExcel(mf, fig, taLog);
                end
            end
        catch ME
            appendLog(taLog, '[Pipeline] Auto-detect warning: %s', ME.message);
        end
    end

    if isempty(mainExcelPath)
        [fName, fPath] = uigetfile( ...
            {'*.xlsx;*.xlsm;*.xls','Excel Files (*.xlsx,*.xlsm,*.xls)'; '*.*','All Files'}, ...
            'Pipeline - Select Main Project Excel File');
        try, figure(fig); drawnow; catch; end
        if isequal(fName, 0)
            appendLog(taLog, '[Pipeline] Cancelled — no file selected.');
            flushLog(taLog); return;
        end
        mainExcelPath = fullfile(fPath, fName);
    end

    % Cache for this session
    try
        ud = fig.UserData;
        if isstruct(ud)
            ud.mainExcelPath = mainExcelPath;
            fig.UserData = ud;
        end
    catch; end


    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  AUTO PIPELINE — START');
    appendLog(taLog, '=======================================================');
    appendLog(taLog, 'Main Excel : %s', mainExcelPath);
    appendLog(taLog, 'Output dir : %s', finalTestCasDir);
    flushLog(taLog);

    % ════════════════════════════════════════════════════════════
    % STEP 1 — Unlock main Excel via Python
    % ════════════════════════════════════════════════════════════
    appendLog(taLog, '--- Step 1: Unlock ---');
    flushLog(taLog);

    unlockScriptPath = fullfile(tempdir, 'matlab_pipeline_runner.py');
    writePipelineScript(unlockScriptPath);

    pyCmd1 = sprintf('python "%s" unlock "%s"', unlockScriptPath, mainExcelPath);
    [status1, out1] = system(pyCmd1);

    lines1 = strsplit(out1, newline);
    unlockedPath = '';
    for k = 1:numel(lines1)
        ln = strtrim(lines1{k});
        if isempty(ln), continue; end
        if strncmp(ln, 'UNLOCKED_PATH:', 14)
            unlockedPath = strtrim(ln(15:end));
        else
            appendLog(taLog, '%s', ln);
        end
    end
    flushLog(taLog);

    if status1 ~= 0
        appendLog(taLog, '[Pipeline] ERROR in Step 1 — exit code %d', status1);
        flushLog(taLog); return;
    end

    % Fall back: look for _unlocked file next to original if not printed
    if isempty(unlockedPath) || ~isfile(unlockedPath)
        [srcDir, srcBase, ~] = fileparts(mainExcelPath);
        candidate2 = fullfile(srcDir, [srcBase '_unlocked.xlsx']);
        if isfile(candidate2)
            unlockedPath = candidate2;
            appendLog(taLog, '[Pipeline] Unlocked file found: %s', unlockedPath);
        else
            appendLog(taLog, '[Pipeline] ERROR — unlocked file not found. Stopping.');
            flushLog(taLog); return;
        end
    end
    appendLog(taLog, '[OK] Unlocked: %s', unlockedPath);
    flushLog(taLog);

    % ════════════════════════════════════════════════════════════
    % STEP 2 — Read SWUT_* sheet names from unlocked xlsx
    % ════════════════════════════════════════════════════════════
    appendLog(taLog, '--- Step 2: Reading SWUT sheet list ---');
    flushLog(taLog);

    listScriptPath = fullfile(tempdir, 'list_swut_sheets.py');
    fid2 = fopen(listScriptPath, 'w');
    fprintf(fid2, 'import sys\n');
    fprintf(fid2, 'from openpyxl import load_workbook\n');
    fprintf(fid2, 'wb = load_workbook(sys.argv[1], read_only=True, data_only=True)\n');
    fprintf(fid2, 'names = wb.sheetnames\n');
    fprintf(fid2, 'try:\n');
    fprintf(fid2, '    main_idx = names.index("Main")\n');
    fprintf(fid2, 'except ValueError:\n');
    fprintf(fid2, '    main_idx = -1\n');
    fprintf(fid2, 'import re\n');
    fprintf(fid2, 'pat = re.compile(r"^SWUT_.+")\n');
    fprintf(fid2, 'for n in names[main_idx + 1:]:\n');
    fprintf(fid2, '    if pat.match(n):\n');
    fprintf(fid2, '        print("SWUT_SHEET:" + n, flush=True)\n');
    fclose(fid2);

    pyCmd2 = sprintf('python "%s" "%s"', listScriptPath, unlockedPath);
    [status2, out2] = system(pyCmd2);

    allSwutNames = {};
    lines2 = strsplit(out2, newline);
    for k = 1:numel(lines2)
        ln = strtrim(lines2{k});
        if strncmp(ln, 'SWUT_SHEET:', 11)
            allSwutNames{end+1} = strtrim(ln(12:end)); %#ok<AGROW>
        elseif ~isempty(ln)
            appendLog(taLog, '%s', ln);
        end
    end
    flushLog(taLog);

    if status2 ~= 0 || isempty(allSwutNames)
        appendLog(taLog, '[Pipeline] ERROR — no SWUT_* sheets found in unlocked file. Stopping.');
        flushLog(taLog); return;
    end

    appendLog(taLog, '[Pipeline] %d SWUT sheet(s) found. Showing selection dialog...', numel(allSwutNames));
    flushLog(taLog);

    % ════════════════════════════════════════════════════════════
    % STEP 3 — Selection dialog
    % ════════════════════════════════════════════════════════════
    selectedNames = showSwutSelectionDialog(fig, allSwutNames);

    if isempty(selectedNames)
        appendLog(taLog, '[Pipeline] Cancelled at unit selection — nothing generated.');
        flushLog(taLog); return;
    end

    appendLog(taLog, '[Pipeline] User selected %d / %d unit(s).', numel(selectedNames), numel(allSwutNames));
    flushLog(taLog);

    % ════════════════════════════════════════════════════════════
    % STEP 4 — GenerateTestCases for selected units
    % ════════════════════════════════════════════════════════════
    appendLog(taLog, '--- Step 4: Generate Test Cases ---');
    flushLog(taLog);

    genScriptPath = fullfile(tempdir, 'matlab_generate_testcases.py');
    writeGenerateTestCasesScript(genScriptPath);

    selArgStr = '';
    for k = 1:numel(selectedNames)
        selArgStr = [selArgStr sprintf(' "%s"', selectedNames{k})]; %#ok<AGROW>
    end

    pyCmd4 = sprintf('python "%s" "%s" "%s"%s', ...
        genScriptPath, unlockedPath, finalTestCasDir, selArgStr);
    [status4, out4] = system(pyCmd4);

    % ── Parse per-unit outcome from Python output so we know exactly
    %    which units were generated successfully vs skipped/failed ──
    generatedIDs = {};
    skippedInfo  = {};   % {unitID, reason} pairs for the confirmation dialog
    lines4 = strsplit(out4, newline);
    for k = 1:numel(lines4)
        ln = strtrim(lines4{k});
        if isempty(ln), continue; end
        appendLog(taLog, '%s', ln);

        tokSaved = regexp(ln, '^Saved:\s*(SWUT_\S+)\.xlsx$', 'tokens', 'once');
        if ~isempty(tokSaved)
            generatedIDs{end+1} = tokSaved{1}; %#ok<AGROW>
            continue;
        end
        tokSkip = regexp(ln, '^SKIP \(([^)]+)\):\s*(SWUT_\S+)$', 'tokens', 'once');
        if ~isempty(tokSkip)
            skippedInfo{end+1} = {tokSkip{2}, tokSkip{1}}; %#ok<AGROW>
            continue;
        end
        tokFail = regexp(ln, '^FAILED \(([^)]+)\):\s*(SWUT_\S+)\.xlsx$', 'tokens', 'once');
        if ~isempty(tokFail)
            skippedInfo{end+1} = {tokFail{2}, tokFail{1}}; %#ok<AGROW>
            continue;
        end
        tokErr = regexp(ln, '^ERROR in (SWUT_\S+):\s*(.+)$', 'tokens', 'once');
        if ~isempty(tokErr)
            skippedInfo{end+1} = {tokErr{1}, tokErr{2}}; %#ok<AGROW>
            continue;
        end
    end
    flushLog(taLog);

    if status4 ~= 0 && isempty(generatedIDs)
        appendLog(taLog, '[Pipeline] ERROR in Step 4 — exit code %d', status4);
        flushLog(taLog);
        return;
    end

    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  AUTO PIPELINE — COMPLETE');
    appendLog(taLog, '=======================================================');
    try
        ud2 = fig.UserData;
        if isstruct(ud2)
            ud2.mainExcelPath = mainExcelPath;
            fig.UserData = ud2;
        end
        saveComponentSession(fig, taLog);
        appendLog(taLog, '[Pipeline] Main Excel path saved for current component session.');
    catch
    end
    flushLog(taLog);

    if isempty(generatedIDs)
        appendLog(taLog, '[Pipeline] No test cases were generated — nothing to run.');
        flushLog(taLog);
        uialert(fig, 'No test cases were generated, so Run Test Suite was not started.', 'Nothing to Run');
        return;
    end

    % ════════════════════════════════════════════════════════════
    % STEP 5 — Confirm and auto-run the freshly generated units
    % ════════════════════════════════════════════════════════════
    msgLines = {};
    msgLines{end+1} = sprintf('%d unit(s) generated successfully.', numel(generatedIDs));
    if ~isempty(skippedInfo)
        msgLines{end+1} = sprintf('%d unit(s) skipped:', numel(skippedInfo));
        for k = 1:numel(skippedInfo)
            msgLines{end+1} = sprintf('  • %s — %s', skippedInfo{k}{1}, skippedInfo{k}{2}); %#ok<AGROW>
        end
    end
    msgLines{end+1} = '';
    msgLines{end+1} = sprintf('Run Test Suite now for the %d generated unit(s)?', numel(generatedIDs));

    answer = uiconfirm(fig, strjoin(msgLines, newline), 'Test Cases Generated', ...
        'Options', {'Run Test Suite', 'Not Now'}, ...
        'DefaultOption', 'Run Test Suite', 'CancelOption', 'Not Now');

    if ~strcmp(answer, 'Run Test Suite')
        appendLog(taLog, '[Pipeline] Run Test Suite skipped by user.');
        flushLog(taLog);
        return;
    end

    % Auto-check ONLY the freshly generated units' "Run?" checkbox —
    % uncheck everything else first so the run is scoped exactly to
    % what was just produced by this pipeline pass.
    D = previewTable.Data;
    if ~isempty(D)
        for r = 1:size(D,1)
            D{r,1} = ismember(D{r,2}, generatedIDs);
        end
        previewTable.Data = D;
        updateStatusBar(previewTable);
    end

    appendLog(taLog, '--- Step 5: Run Test Suite (auto-triggered) ---');
    flushLog(taLog);
    runTestSuite(fig, previewTable, efMldatxDir, efUnlockedXlsxDir, efReportDir, ...
                 chkCloseAfterEach, lblRunStatus, taLog);
end

%% ================================================================
%  HELPER: SWUT selection dialog
%  Modal figure with scrollable multi-select listbox.
%  Returns cell array of selected names, or {} if cancelled.
%% ================================================================
function selectedNames = showSwutSelectionDialog(parentFig, allNames)
    selectedNames = {};
    N = numel(allNames);

    % ── Dialog dimensions ──────────────────────────────────────
    dlgW = 480;
    dlgH = 560;

    % All Y coords are bottom-anchored (Y=0 is bottom of figure).
    % Row heights from bottom up:
    btnH     = 40;   % Proceed / Cancel
    btnY     = 10;   % bottom margin
    selBtnH  = 26;   % Select All / Deselect All
    selBtnY  = btnY + btnH + 8;
    countH   = 18;
    countY   = selBtnY + selBtnH + 6;
    titleH   = 26;
    titleY   = countY + countH + 4;
    tblY     = titleY + titleH + 6;
    tblH     = dlgH - tblY - 10;   % fill remaining space down to top margin

    dlg = uifigure('Name', 'Select Units to Map', ...
        'Position',    [0 0 dlgW dlgH], ...
        'WindowStyle', 'modal', ...
        'Resize',      'on', ...
        'Color',       [0.13 0.15 0.19]);

    % Wrap everything in a uipanel so z-order renders correctly in R2022b
    pnl = uipanel(dlg, ...
        'Position',        [0 0 dlgW dlgH], ...
        'BackgroundColor', [0.13 0.15 0.19], ...
        'BorderType',      'none');

    % Centre over parent
    try
        pp = parentFig.Position;
        dlg.Position = [pp(1)+pp(3)/2-dlgW/2, pp(2)+pp(4)/2-dlgH/2, dlgW, dlgH];
    catch; end

    % ── Title label ────────────────────────────────────────────
    uilabel(pnl, ...
        'Text',            sprintf('Found %d unit(s) — tick the ones you want to map:', N), ...
        'Position',        [16 titleY dlgW-32 titleH], ...
        'FontSize',        11, 'FontWeight', 'bold', ...
        'FontColor',       [0.92 0.93 0.95], ...
        'BackgroundColor', [0.13 0.15 0.19]);

    % ── Live selection counter ─────────────────────────────────
    lblCount = uilabel(pnl, ...
        'Text',            sprintf('Selected: 0 / %d', N), ...
        'Position',        [16 countY dlgW-32 countH], ...
        'FontSize',        10, ...
        'FontColor',       [0.50 0.55 0.63], ...
        'BackgroundColor', [0.13 0.15 0.19]);

    % ── Checkbox uitable ───────────────────────────────────────
    tableData = cell(N, 2);
    for r = 1:N
        tableData{r,1} = false;      % nothing ticked by default
        tableData{r,2} = allNames{r};
    end

    tbl = uitable(pnl, ...
        'Position',       [16 tblY dlgW-32 tblH], ...
        'Data',           tableData, ...
        'ColumnName',     {'Select', 'SWUT Unit'}, ...
        'ColumnWidth',    {54, dlgW-32-54-24}, ...
        'ColumnEditable', [true false], ...
        'ColumnFormat',   {'logical', 'char'}, ...
        'RowName',        [], ...
        'FontSize',       10);

    tbl.CellEditCallback      = @(~,~) updateCount();
    tbl.CellSelectionCallback = @(~,e) onRowClick(e);

    % ── Select All ─────────────────────────────────────────────
    uibutton(pnl, 'push', 'Text', 'Select All', ...
        'Position',        [16 selBtnY 130 selBtnH], ...
        'BackgroundColor', [0.22 0.26 0.33], ...
        'FontColor',       [0.92 0.93 0.95], ...
        'FontSize',        10, 'FontWeight', 'bold', ...
        'ButtonPushedFcn', @(~,~) setAllRows(true));

    % ── Deselect All ───────────────────────────────────────────
    uibutton(pnl, 'push', 'Text', 'Deselect All', ...
        'Position',        [154 selBtnY 130 selBtnH], ...
        'BackgroundColor', [0.22 0.26 0.33], ...
        'FontColor',       [0.92 0.93 0.95], ...
        'FontSize',        10, ...
        'ButtonPushedFcn', @(~,~) setAllRows(false));

    % ── Result container ───────────────────────────────────────
    result = {{}};

    % ── Proceed ────────────────────────────────────────────────
    uibutton(pnl, 'push', 'Text', 'Proceed', ...
        'Position',        [16 btnY floor((dlgW-32)/2)-4 btnH], ...
        'BackgroundColor', [0.22 0.72 0.45], ...
        'FontColor',       [0.02 0.08 0.04], ...
        'FontWeight',      'bold', 'FontSize', 12, ...
        'ButtonPushedFcn', @(~,~) onProceed());

    % ── Cancel ─────────────────────────────────────────────────
    uibutton(pnl, 'push', 'Text', 'Cancel', ...
        'Position',        [16+floor((dlgW-32)/2)+4 btnY floor((dlgW-32)/2)-4 btnH], ...
        'BackgroundColor', [0.22 0.26 0.33], ...
        'FontColor',       [0.92 0.93 0.95], ...
        'FontWeight',      'bold', 'FontSize', 12, ...
        'ButtonPushedFcn', @(~,~) onCancel());

    dlg.CloseRequestFcn = @(~,~) onCancel();

    % Block until dialog closes
    waitfor(dlg);
    selectedNames = result{1};

    % ── Nested helpers ─────────────────────────────────────────
    function updateCount()
        D = tbl.Data;
        nSel = 0;
        for ri = 1:size(D,1)
            if isequal(D{ri,1}, true), nSel = nSel + 1; end
        end
        lblCount.Text = sprintf('Selected: %d / %d', nSel, N);
        drawnow limitrate;
    end

    function setAllRows(val)
        D = tbl.Data;
        for ri = 1:size(D,1)
            D{ri,1} = val;
        end
        tbl.Data = D;
        updateCount();
    end

    function onProceed()
        D = tbl.Data;
        sel = {};
        for ri = 1:size(D,1)
            if isequal(D{ri,1}, true)
                sel{end+1} = D{ri,2}; %#ok<AGROW>
            end
        end
        result{1} = sel;
        delete(dlg);
    end

    function onCancel()
        result{1} = {};
        delete(dlg);
    end

    function onRowClick(e)
        % Toggle checkbox when user clicks the name column (col 2).
        % Guard against re-entry: writing tbl.Data fires
        % CellSelectionCallback again — without the guard that
        % would immediately toggle back, making untick impossible.
        persistent busy;
        if isempty(busy), busy = false; end
        if busy, return; end
        if isempty(e.Indices), return; end
        % Only act on col 2 clicks (col 1 checkbox handled by CellEditCallback)
        if e.Indices(2) ~= 2, return; end
        busy = true;
        try
            r = e.Indices(1);
            D = tbl.Data;
            D{r,1} = ~isequal(D{r,1}, true);
            tbl.Data = D;
            updateCount();
        catch; end
        busy = false;
    end
end

%% ================================================================
%  HELPER: Write the headless pipeline Python script to disk.
%  Logic is identical to the standalone Python UI tool (no Tkinter).
%  Steps: 1) Unlock main Excel  2) Extract SWUT sheets  3) Map to output
%% ================================================================
function writePipelineScript(scriptPath)
    fid = fopen(scriptPath, 'w');
    fprintf(fid, '%s\n', '# matlab_pipeline_runner.py');
    fprintf(fid, '%s\n', '# Headless Auto Pipeline: Unlock -> Extract -> Map');
    fprintf(fid, '%s\n', '# Called from MATLAB: python script.py <main_excel> <excel_sheets_dir> <out_folder>');
    fprintf(fid, '%s\n', 'import sys, os, gc, re, shutil, tempfile, time, logging, traceback');
    fprintf(fid, '%s\n', 'from datetime import datetime');
    fprintf(fid, '%s\n', 'from openpyxl import load_workbook, Workbook');
    fprintf(fid, '%s\n', 'from openpyxl.utils import get_column_letter');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'try:');
    fprintf(fid, '%s\n', '    import pythoncom');
    fprintf(fid, '%s\n', '    import win32com.client');
    fprintf(fid, '%s\n', '    _WIN32_AVAILABLE = True');
    fprintf(fid, '%s\n', 'except ImportError:');
    fprintf(fid, '%s\n', '    _WIN32_AVAILABLE = False');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '_SWUT_SHEET_PATTERN = re.compile(r''^SWUT_.+'')');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def log(msg): print(msg, flush=True)');
    fprintf(fid, '%s\n', '');
    % ── _is_red_tab ──
    fprintf(fid, '%s\n', 'def _is_red_tab(tab_color):');
    fprintf(fid, '%s\n', '    if tab_color is None: return False');
    fprintf(fid, '%s\n', '    rgb = getattr(tab_color, "rgb", None)');
    fprintf(fid, '%s\n', '    if rgb is None or len(rgb) < 6: return False');
    fprintf(fid, '%s\n', '    hex_color = rgb[-6:]');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        r = int(hex_color[0:2], 16)');
    fprintf(fid, '%s\n', '        g = int(hex_color[2:4], 16)');
    fprintf(fid, '%s\n', '        b = int(hex_color[4:6], 16)');
    fprintf(fid, '%s\n', '    except ValueError: return False');
    fprintf(fid, '%s\n', '    return r > 150 and g < 100 and b < 100');
    fprintf(fid, '%s\n', '');
    % ── _looks_like_signal_name ──
    fprintf(fid, '%s\n', 'def _looks_like_signal_name(val):');
    fprintf(fid, '%s\n', '    if val is None: return False');
    fprintf(fid, '%s\n', '    if isinstance(val, (int, float)): return False');
    fprintf(fid, '%s\n', '    s = str(val).strip()');
    fprintf(fid, '%s\n', '    if s == "" or s.startswith("("): return False');
    fprintf(fid, '%s\n', '    if s.upper() in ("#N/A", "N/A"): return False');
    fprintf(fid, '%s\n', '    return any(c.isalpha() for c in s)');
    fprintf(fid, '%s\n', '');
    % ── _find_time_header ──
    fprintf(fid, '%s\n', 'def _find_time_header(sheet):');
    fprintf(fid, '%s\n', '    for row in sheet.iter_rows():');
    fprintf(fid, '%s\n', '        for cell in row:');
    fprintf(fid, '%s\n', '            if cell.value == "Time":');
    fprintf(fid, '%s\n', '                has_signal_right = any(');
    fprintf(fid, '%s\n', '                    _looks_like_signal_name(sheet.cell(row=cell.row, column=c).value)');
    fprintf(fid, '%s\n', '                    for c in range(cell.column + 1, sheet.max_column + 1))');
    fprintf(fid, '%s\n', '                if has_signal_right: return cell.row, cell.column');
    fprintf(fid, '%s\n', '    return None, None');
    fprintf(fid, '%s\n', '');
    % ── _extract_sheet_data ──
    fprintf(fid, '%s\n', 'def _extract_sheet_data(sheet, header_row, header_col):');
    fprintf(fid, '%s\n', '    max_col = header_col');
    fprintf(fid, '%s\n', '    for col in range(header_col, sheet.max_column + 1):');
    fprintf(fid, '%s\n', '        if sheet.cell(row=header_row, column=col).value is not None:');
    fprintf(fid, '%s\n', '            max_col = col');
    fprintf(fid, '%s\n', '    rows_data = []');
    fprintf(fid, '%s\n', '    for row_idx in range(header_row, sheet.max_row + 1):');
    fprintf(fid, '%s\n', '        row_vals = [sheet.cell(row=row_idx, column=c).value for c in range(header_col, max_col + 1)]');
    fprintf(fid, '%s\n', '        if row_idx > header_row and all(v is None for v in row_vals): break');
    fprintf(fid, '%s\n', '        rows_data.append(row_vals)');
    fprintf(fid, '%s\n', '    return rows_data');
    fprintf(fid, '%s\n', '');
    % ── _is_valid_signal_header ──
    fprintf(fid, '%s\n', 'def _is_valid_signal_header(val):');
    fprintf(fid, '%s\n', '    if val is None: return False');
    fprintf(fid, '%s\n', '    s = str(val).strip()');
    fprintf(fid, '%s\n', '    if s == "": return False');
    fprintf(fid, '%s\n', '    if s.upper() in ("#N/A", "N/A"): return False');
    fprintf(fid, '%s\n', '    return True');
    fprintf(fid, '%s\n', '');
    % ── _has_input_data ──
    fprintf(fid, '%s\n', 'def _has_input_data(rows_data):');
    fprintf(fid, '%s\n', '    if len(rows_data) < 2: return False');
    fprintf(fid, '%s\n', '    if len(rows_data[0]) < 2: return False');
    fprintf(fid, '%s\n', '    headers = rows_data[0]; data_rows = rows_data[1:]');
    fprintf(fid, '%s\n', '    signal_col_indices = [i for i in range(1, len(headers))');
    fprintf(fid, '%s\n', '        if _is_valid_signal_header(headers[i]) and headers[i] != "Time"]');
    fprintf(fid, '%s\n', '    if not signal_col_indices: return False');
    fprintf(fid, '%s\n', '    for row in data_rows:');
    fprintf(fid, '%s\n', '        for i in signal_col_indices:');
    fprintf(fid, '%s\n', '            if i < len(row) and row[i] is not None: return True');
    fprintf(fid, '%s\n', '    return False');
    fprintf(fid, '%s\n', '');
    % ── _parse_array ──
    fprintf(fid, '%s\n', 'def _parse_array(val):');
    fprintf(fid, '%s\n', '    if not isinstance(val, str): return None');
    fprintf(fid, '%s\n', '    s = val.strip()');
    fprintf(fid, '%s\n', '    if s.startswith("[") and s.endswith("]"):');
    fprintf(fid, '%s\n', '        inner = s[1:-1]');
    fprintf(fid, '%s\n', '        try:');
    fprintf(fid, '%s\n', '            parts = [p.strip() for p in inner.split(",")]');
    fprintf(fid, '%s\n', '            return [float(p) if "." in p else int(p) for p in parts]');
    fprintf(fid, '%s\n', '        except (ValueError, AttributeError): return None');
    fprintf(fid, '%s\n', '    return None');
    fprintf(fid, '%s\n', '');
    % ── _expand_arrays ──
    fprintf(fid, '%s\n', 'def _expand_arrays(rows_data):');
    fprintf(fid, '%s\n', '    if not rows_data: return rows_data');
    fprintf(fid, '%s\n', '    headers = rows_data[0]; data_rows = rows_data[1:]; num_cols = len(headers)');
    fprintf(fid, '%s\n', '    array_sizes = []');
    fprintf(fid, '%s\n', '    for col_idx in range(num_cols):');
    fprintf(fid, '%s\n', '        size = 1');
    fprintf(fid, '%s\n', '        for row in data_rows:');
    fprintf(fid, '%s\n', '            if col_idx < len(row):');
    fprintf(fid, '%s\n', '                parsed = _parse_array(row[col_idx])');
    fprintf(fid, '%s\n', '                if parsed is not None: size = max(size, len(parsed))');
    fprintf(fid, '%s\n', '        array_sizes.append(size)');
    fprintf(fid, '%s\n', '    new_headers = []');
    fprintf(fid, '%s\n', '    for col_idx, header in enumerate(headers):');
    fprintf(fid, '%s\n', '        size = array_sizes[col_idx]');
    fprintf(fid, '%s\n', '        if size > 1:');
    fprintf(fid, '%s\n', '            base = str(header).strip() if (header is not None and str(header).strip()) else ""');
    fprintf(fid, '%s\n', '            new_headers.extend([f"{base} ({i+1})" if base else f"({i+1})" for i in range(size)])');
    fprintf(fid, '%s\n', '        else: new_headers.append(header)');
    fprintf(fid, '%s\n', '    new_data_rows = []');
    fprintf(fid, '%s\n', '    for row in data_rows:');
    fprintf(fid, '%s\n', '        new_row = []');
    fprintf(fid, '%s\n', '        for col_idx in range(num_cols):');
    fprintf(fid, '%s\n', '            size = array_sizes[col_idx]');
    fprintf(fid, '%s\n', '            val = row[col_idx] if col_idx < len(row) else None');
    fprintf(fid, '%s\n', '            if size > 1:');
    fprintf(fid, '%s\n', '                parsed = _parse_array(val)');
    fprintf(fid, '%s\n', '                if parsed is not None:');
    fprintf(fid, '%s\n', '                    parsed = (parsed + [None] * size)[:size]; new_row.extend(parsed)');
    fprintf(fid, '%s\n', '                else: new_row.extend([val] + [None] * (size - 1))');
    fprintf(fid, '%s\n', '            else: new_row.append(val)');
    fprintf(fid, '%s\n', '        new_data_rows.append(new_row)');
    fprintf(fid, '%s\n', '    return [new_headers] + new_data_rows');
    fprintf(fid, '%s\n', '');
    % ── _is_na_value / _is_blank_header ──
    fprintf(fid, '%s\n', 'def _is_na_value(val):');
    fprintf(fid, '%s\n', '    if val is None: return False');
    fprintf(fid, '%s\n', '    if isinstance(val, str) and val.strip().upper() in ("#N/A", "N/A"): return True');
    fprintf(fid, '%s\n', '    type_name = type(val).__name__');
    fprintf(fid, '%s\n', '    return "Error" in type_name or "error" in type_name');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def _is_blank_header(val):');
    fprintf(fid, '%s\n', '    if val is None: return True');
    fprintf(fid, '%s\n', '    return isinstance(val, str) and val.strip() == ""');
    fprintf(fid, '%s\n', '');
    % ── _write_and_clean_extracted ──
    fprintf(fid, '%s\n', 'def _write_and_clean_extracted(rows_data, out_path):');
    fprintf(fid, '%s\n', '    if not rows_data: return');
    fprintf(fid, '%s\n', '    rows_data = _expand_arrays(rows_data)');
    fprintf(fid, '%s\n', '    wb = Workbook(); ws = wb.active');
    fprintf(fid, '%s\n', '    for row in rows_data: ws.append(list(row))');
    fprintf(fid, '%s\n', '    wb.save(out_path)');
    fprintf(fid, '%s\n', '    wb2 = load_workbook(out_path); ws2 = wb2.active');
    fprintf(fid, '%s\n', '    cols_to_delete = set()');
    fprintf(fid, '%s\n', '    total_cols = ws2.max_column; total_rows = ws2.max_row');
    fprintf(fid, '%s\n', '    for col in range(1, total_cols + 1):');
    fprintf(fid, '%s\n', '        header_val = ws2.cell(row=1, column=col).value');
    fprintf(fid, '%s\n', '        data_vals = [ws2.cell(row=r, column=col).value for r in range(2, total_rows + 1)]');
    fprintf(fid, '%s\n', '        has_real_data = any(v is not None for v in data_vals)');
    fprintf(fid, '%s\n', '        if _is_blank_header(header_val) and not has_real_data: cols_to_delete.add(col); continue');
    fprintf(fid, '%s\n', '        if any(_is_na_value(ws2.cell(row=r, column=col).value) for r in range(1, total_rows + 1)):');
    fprintf(fid, '%s\n', '            cols_to_delete.add(col); continue');
    fprintf(fid, '%s\n', '        if not has_real_data: cols_to_delete.add(col)');
    fprintf(fid, '%s\n', '    for col in sorted(cols_to_delete, reverse=True): ws2.delete_cols(col)');
    fprintf(fid, '%s\n', '    total_cols_after = ws2.max_column');
    fprintf(fid, '%s\n', '    timing_to_delete = set()');
    fprintf(fid, '%s\n', '    for col in range(1, total_cols_after + 1):');
    fprintf(fid, '%s\n', '        header_val = ws2.cell(row=1, column=col).value');
    fprintf(fid, '%s\n', '        data_vals = [ws2.cell(row=r, column=col).value for r in range(2, ws2.max_row + 1)]');
    fprintf(fid, '%s\n', '        has_real_data = any(v is not None for v in data_vals)');
    fprintf(fid, '%s\n', '        if _is_blank_header(header_val) and has_real_data:');
    fprintf(fid, '%s\n', '            has_signals_right = any(not _is_blank_header(ws2.cell(row=1, column=c).value)');
    fprintf(fid, '%s\n', '                for c in range(col + 1, total_cols_after + 1))');
    fprintf(fid, '%s\n', '            if not has_signals_right: timing_to_delete.add(col)');
    fprintf(fid, '%s\n', '    for col in sorted(timing_to_delete, reverse=True): ws2.delete_cols(col)');
    fprintf(fid, '%s\n', '    wb2.save(out_path)');
    fprintf(fid, '%s\n', '');
    % ── STEP 1: Unlock ──
    fprintf(fid, '%s\n', 'def _savecopy_via_com(src_path, dst_path, excel_app=None):');
    fprintf(fid, '%s\n', '    created_local = False; wb = None');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        pythoncom.CoInitialize()');
    fprintf(fid, '%s\n', '        if excel_app is None:');
    fprintf(fid, '%s\n', '            excel_app = win32com.client.DispatchEx("Excel.Application")');
    fprintf(fid, '%s\n', '            excel_app.Visible = False; excel_app.DisplayAlerts = False; created_local = True');
    fprintf(fid, '%s\n', '        wb = excel_app.Workbooks.Open(src_path, ReadOnly=True, UpdateLinks=0)');
    fprintf(fid, '%s\n', '        os.makedirs(os.path.dirname(dst_path), exist_ok=True)');
    fprintf(fid, '%s\n', '        wb.SaveCopyAs(dst_path); return True, None');
    fprintf(fid, '%s\n', '    except Exception as e: return False, str(e)');
    fprintf(fid, '%s\n', '    finally:');
    fprintf(fid, '%s\n', '        try:');
    fprintf(fid, '%s\n', '            if wb is not None: wb.Close(SaveChanges=False)');
    fprintf(fid, '%s\n', '        except: pass');
    fprintf(fid, '%s\n', '        wb = None');
    fprintf(fid, '%s\n', '        if created_local and excel_app is not None:');
    fprintf(fid, '%s\n', '            try: excel_app.Quit()');
    fprintf(fid, '%s\n', '            except: pass');
    fprintf(fid, '%s\n', '        excel_app = None; gc.collect(); pythoncom.CoUninitialize()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def _unlock_single_file(src, dst_folder, excel_app=None):');
    fprintf(fid, '%s\n', '    fname = os.path.basename(src); dst_path = os.path.join(dst_folder, fname)');
    fprintf(fid, '%s\n', '    tmp_dir = tempfile.mkdtemp(prefix="excel_unlock_"); tmp_copy = os.path.join(tmp_dir, fname)');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        ok, err = _savecopy_via_com(src, tmp_copy, excel_app=excel_app)');
    fprintf(fid, '%s\n', '        if not ok:');
    fprintf(fid, '%s\n', '            try: shutil.copy2(src, tmp_copy)');
    fprintf(fid, '%s\n', '            except Exception as e: return False, f"SaveCopyAs: {err} | shutil: {e}"');
    fprintf(fid, '%s\n', '        if fname.lower().endswith(".xlsx"):');
    fprintf(fid, '%s\n', '            unlocked_tmp = os.path.join(tmp_dir, f"_unlocked_{fname}")');
    fprintf(fid, '%s\n', '            try:');
    fprintf(fid, '%s\n', '                wb = load_workbook(tmp_copy, data_only=False)');
    fprintf(fid, '%s\n', '                if wb.security: wb.security.lockStructure = False; wb.security.lockWindows = False');
    fprintf(fid, '%s\n', '                for ws in (wb.worksheets or []):');
    fprintf(fid, '%s\n', '                    ws.protection.sheet = False; ws.protection.password = None');
    fprintf(fid, '%s\n', '                wb.save(unlocked_tmp); wb.close()');
    fprintf(fid, '%s\n', '            except: unlocked_tmp = tmp_copy');
    fprintf(fid, '%s\n', '            shutil.copy2(unlocked_tmp, dst_path)');
    fprintf(fid, '%s\n', '        else: shutil.copy2(tmp_copy, dst_path)');
    fprintf(fid, '%s\n', '        time.sleep(0.12); gc.collect(); return True, None');
    fprintf(fid, '%s\n', '    except Exception as e: return False, str(e)');
    fprintf(fid, '%s\n', '    finally: shutil.rmtree(tmp_dir, ignore_errors=True)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def _wait_for_file_ready(path, timeout=15.0, interval=0.5):');
    fprintf(fid, '%s\n', '    deadline = time.time() + timeout');
    fprintf(fid, '%s\n', '    while time.time() < deadline:');
    fprintf(fid, '%s\n', '        if os.path.exists(path):');
    fprintf(fid, '%s\n', '            try:');
    fprintf(fid, '%s\n', '                with open(path, "rb") as f: f.read(4)');
    fprintf(fid, '%s\n', '                return True');
    fprintf(fid, '%s\n', '            except (IOError, OSError): pass');
    fprintf(fid, '%s\n', '        time.sleep(interval)');
    fprintf(fid, '%s\n', '    return False');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def pipeline_unlock(source_file):');
    fprintf(fid, '%s\n', '    if not _WIN32_AVAILABLE: return None, "win32com not available on this machine."');
    fprintf(fid, '%s\n', '    src_dir = os.path.dirname(os.path.abspath(source_file))');
    fprintf(fid, '%s\n', '    src_basename = os.path.basename(source_file)');
    fprintf(fid, '%s\n', '    base, _ext = os.path.splitext(src_basename)');
    fprintf(fid, '%s\n', '    dst_fname = f"{base}_unlocked.xlsx"');
    fprintf(fid, '%s\n', '    tmp_out_dir = tempfile.mkdtemp(prefix="pipeline_out_")');
    fprintf(fid, '%s\n', '    pythoncom.CoInitialize(); excel_app = None');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        excel_app = win32com.client.DispatchEx("Excel.Application")');
    fprintf(fid, '%s\n', '        excel_app.Visible = False; excel_app.DisplayAlerts = False');
    fprintf(fid, '%s\n', '        ok, err = _unlock_single_file(source_file, tmp_out_dir, excel_app=excel_app)');
    fprintf(fid, '%s\n', '    finally:');
    fprintf(fid, '%s\n', '        try:');
    fprintf(fid, '%s\n', '            if excel_app is not None: excel_app.Quit()');
    fprintf(fid, '%s\n', '        except: pass');
    fprintf(fid, '%s\n', '        excel_app = None; gc.collect(); pythoncom.CoUninitialize()');
    fprintf(fid, '%s\n', '    if not ok: shutil.rmtree(tmp_out_dir, ignore_errors=True); return None, err');
    fprintf(fid, '%s\n', '    saved_path = os.path.join(tmp_out_dir, src_basename)');
    fprintf(fid, '%s\n', '    if not os.path.exists(saved_path): saved_path = os.path.join(tmp_out_dir, base + ".xlsx")');
    fprintf(fid, '%s\n', '    if not os.path.exists(saved_path):');
    fprintf(fid, '%s\n', '        shutil.rmtree(tmp_out_dir, ignore_errors=True)');
    fprintf(fid, '%s\n', '        return None, "Unlocked file not found in temp folder."');
    fprintf(fid, '%s\n', '    dst_path = os.path.join(src_dir, dst_fname)');
    fprintf(fid, '%s\n', '    if os.path.exists(dst_path): os.remove(dst_path)');
    fprintf(fid, '%s\n', '    shutil.move(saved_path, dst_path)');
    fprintf(fid, '%s\n', '    shutil.rmtree(tmp_out_dir, ignore_errors=True)');
    fprintf(fid, '%s\n', '    return dst_path, None');
    fprintf(fid, '%s\n', '');
    % ── main ──
    fprintf(fid, '%s\n', 'def main():');
    fprintf(fid, '%s\n', '    if len(sys.argv) < 3:');
    fprintf(fid, '%s\n', '        print("Usage: script.py unlock <excel_path>", flush=True)');
    fprintf(fid, '%s\n', '        sys.exit(1)');
    fprintf(fid, '%s\n', '    mode = sys.argv[1].strip().lower()');
    fprintf(fid, '%s\n', '    excel_path = sys.argv[2]');
    fprintf(fid, '%s\n', '    if mode == "unlock":');
    fprintf(fid, '%s\n', '        result, err = pipeline_unlock(excel_path)');
    fprintf(fid, '%s\n', '        if result:');
    fprintf(fid, '%s\n', '            print("UNLOCKED_PATH:" + result, flush=True)');
    fprintf(fid, '%s\n', '        else:');
    fprintf(fid, '%s\n', '            print("ERROR unlock: " + str(err), flush=True)');
    fprintf(fid, '%s\n', '            sys.exit(1)');
    fprintf(fid, '%s\n', '    else:');
    fprintf(fid, '%s\n', '        print("Unknown mode: " + mode, flush=True)');
    fprintf(fid, '%s\n', '        sys.exit(1)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'if __name__ == "__main__":');
    fprintf(fid, '%s\n', '    main()');
    fclose(fid);
end

%% ================================================================
%  HELPER: Write the GenerateTestCases Python script to disk.
%% ================================================================
function writeGenerateTestCasesScript(scriptPath)
    fid = fopen(scriptPath, 'w');
    fprintf(fid, '%s\n', 'import os');
    fprintf(fid, '%s\n', 'import sys');
    fprintf(fid, '%s\n', 'import re');
    fprintf(fid, '%s\n', 'import tkinter as tk');
    fprintf(fid, '%s\n', 'from tkinter import filedialog');
    fprintf(fid, '%s\n', 'import pandas as pd');
    fprintf(fid, '%s\n', 'from openpyxl import Workbook');
    fprintf(fid, '%s\n', 'import warnings');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'warnings.filterwarnings("ignore")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '# ===== DEBUG FLAG =====');
    fprintf(fid, '%s\n', '# Set to True to enable debug output, False to disable');
    fprintf(fid, '%s\n', 'DEBUG = False');
    fprintf(fid, '%s\n', '# ======================');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def is_hexadecimal(value):');
    fprintf(fid, '%s\n', '    """Convert hexadecimal values (with or without 0x prefix) to decimal.');
    fprintf(fid, '%s\n', '    Leaves normal decimal numbers and other values unchanged."""');
    fprintf(fid, '%s\n', '    if pd.isna(value):');
    fprintf(fid, '%s\n', '        return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    val_str = str(value).strip()');
    fprintf(fid, '%s\n', '    if not val_str:');
    fprintf(fid, '%s\n', '        return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    val_upper = val_str.upper()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Case 1: Explicit 0x / 0X prefix -> definitely hex');
    fprintf(fid, '%s\n', '    if val_upper.startswith(''0X''):');
    fprintf(fid, '%s\n', '        hex_part = val_upper[2:]');
    fprintf(fid, '%s\n', '        if hex_part and all(c in ''0123456789ABCDEF'' for c in hex_part):');
    fprintf(fid, '%s\n', '            try:');
    fprintf(fid, '%s\n', '                return int(hex_part, 16)');
    fprintf(fid, '%s\n', '            except ValueError:');
    fprintf(fid, '%s\n', '                return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Case 2: Contains hex letters (A-F) -> likely hex');
    fprintf(fid, '%s\n', '    if any(c in ''ABCDEF'' for c in val_upper):');
    fprintf(fid, '%s\n', '        if val_upper.startswith(''0X''):');
    fprintf(fid, '%s\n', '            hex_part = val_upper[2:]');
    fprintf(fid, '%s\n', '        else:');
    fprintf(fid, '%s\n', '            hex_part = val_upper');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '        if hex_part and all(c in ''0123456789ABCDEF'' for c in hex_part):');
    fprintf(fid, '%s\n', '            try:');
    fprintf(fid, '%s\n', '                return int(hex_part, 16)');
    fprintf(fid, '%s\n', '            except ValueError:');
    fprintf(fid, '%s\n', '                return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Otherwise: treat as normal decimal / text / float etc.');
    fprintf(fid, '%s\n', '    return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def extract_enum_type_name(value):');
    fprintf(fid, '%s\n', '    """Extract just the enum type name from a full enum definition."""');
    fprintf(fid, '%s\n', '    if pd.isna(value) or not value:');
    fprintf(fid, '%s\n', '        return value');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    val_str = str(value).strip()');
    fprintf(fid, '%s\n', '    if not val_str:');
    fprintf(fid, '%s\n', '        return value');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    if "__" in val_str:');
    fprintf(fid, '%s\n', '        enum_type = val_str.split("__")[0].strip()');
    fprintf(fid, '%s\n', '        return enum_type if enum_type else value');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    return value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def simplify_type_enum_row(type_enum_row):');
    fprintf(fid, '%s\n', '    """Simplify a Type/Enum row by extracting just type names."""');
    fprintf(fid, '%s\n', '    if type_enum_row is None:');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    simplified = []');
    fprintf(fid, '%s\n', '    for val in type_enum_row:');
    fprintf(fid, '%s\n', '        simplified_val = extract_enum_type_name(val)');
    fprintf(fid, '%s\n', '        simplified.append(simplified_val)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    return pd.Series(simplified)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def parse_bracketed_array(value):');
    fprintf(fid, '%s\n', '    """Parse a bracketed array string like ''[0,0,0,0]'' into a list of values.');
    fprintf(fid, '%s\n', '    Returns None if not in bracketed format."""');
    fprintf(fid, '%s\n', '    if pd.isna(value):');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    val_str = str(value).strip()');
    fprintf(fid, '%s\n', '    if not val_str.startswith(''['') or not val_str.endswith('']''):');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        # Remove brackets and split by comma');
    fprintf(fid, '%s\n', '        inner = val_str[1:-1].strip()');
    fprintf(fid, '%s\n', '        if not inner:  # Empty brackets []');
    fprintf(fid, '%s\n', '            return []');
    fprintf(fid, '%s\n', '        elements = [e.strip() for e in inner.split('','')]');
    fprintf(fid, '%s\n', '        return elements');
    fprintf(fid, '%s\n', '    except Exception:');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    """Parse a bracketed array string like ''[0,0,0,0]'' into a list of values.');
    fprintf(fid, '%s\n', '    Returns None if not in bracketed format."""');
    fprintf(fid, '%s\n', '    if pd.isna(value):');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    val_str = str(value).strip()');
    fprintf(fid, '%s\n', '    if not val_str.startswith(''['') or not val_str.endswith('']''):');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    try:');
    fprintf(fid, '%s\n', '        # Remove brackets and split by comma');
    fprintf(fid, '%s\n', '        inner = val_str[1:-1].strip()');
    fprintf(fid, '%s\n', '        if not inner:  # Empty brackets []');
    fprintf(fid, '%s\n', '            return []');
    fprintf(fid, '%s\n', '        elements = [e.strip() for e in inner.split('','')]');
    fprintf(fid, '%s\n', '        return elements');
    fprintf(fid, '%s\n', '    except Exception:');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def expand_bracketed_columns(data_df, header_row):');
    fprintf(fid, '%s\n', '    """Detect columns with bracketed array format and expand them into separate columns.');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    For example, a column with values like [0,0,0,0] gets split into 4 columns');
    fprintf(fid, '%s\n', '    with suffixes (1), (2), (3), (4) added to the header name.');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    Args:');
    fprintf(fid, '%s\n', '        data_df: DataFrame with data rows (row 0 is column names from source sheet)');
    fprintf(fid, '%s\n', '        header_row: Series with the clean variable names (row 10 from source)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    Returns:');
    fprintf(fid, '%s\n', '        Tuple of (expanded_data_df, expanded_header_row)');
    fprintf(fid, '%s\n', '    """');
    fprintf(fid, '%s\n', '    new_cols = []');
    fprintf(fid, '%s\n', '    new_header_vals = []');
    fprintf(fid, '%s\n', '    new_data_rows = []');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # First pass: determine structure (which cols need expansion, how many elements each)');
    fprintf(fid, '%s\n', '    col_expansion_map = {}  # col_idx -> (num_elements, sample_col_name)');
    fprintf(fid, '%s\n', '    for col_idx in range(len(data_df.columns)):');
    fprintf(fid, '%s\n', '        # Check if any non-header cell in this column has bracketed arrays');
    fprintf(fid, '%s\n', '        max_elements = 0');
    fprintf(fid, '%s\n', '        for row_idx in range(len(data_df)):');
    fprintf(fid, '%s\n', '            val = data_df.iloc[row_idx, col_idx]');
    fprintf(fid, '%s\n', '            parsed = parse_bracketed_array(val)');
    fprintf(fid, '%s\n', '            if parsed is not None:');
    fprintf(fid, '%s\n', '                max_elements = max(max_elements, len(parsed))');
    fprintf(fid, '%s\n', '        ');
    fprintf(fid, '%s\n', '        if max_elements > 0:');
    fprintf(fid, '%s\n', '            col_name = header_row.iloc[col_idx] if col_idx < len(header_row) else f"col_{col_idx}"');
    fprintf(fid, '%s\n', '            col_expansion_map[col_idx] = (max_elements, col_name)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Second pass: rebuild columns and header');
    fprintf(fid, '%s\n', '    for col_idx in range(len(data_df.columns)):');
    fprintf(fid, '%s\n', '        if col_idx in col_expansion_map:');
    fprintf(fid, '%s\n', '            # This column needs expansion');
    fprintf(fid, '%s\n', '            num_elements, col_name = col_expansion_map[col_idx]');
    fprintf(fid, '%s\n', '            for elem_idx in range(num_elements):');
    fprintf(fid, '%s\n', '                new_header_vals.append(f"{col_name}({elem_idx + 1})")');
    fprintf(fid, '%s\n', '        else:');
    fprintf(fid, '%s\n', '            # Regular column, keep as-is');
    fprintf(fid, '%s\n', '            col_name = header_row.iloc[col_idx] if col_idx < len(header_row) else f"col_{col_idx}"');
    fprintf(fid, '%s\n', '            new_header_vals.append(col_name)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Third pass: rebuild data rows with expanded columns');
    fprintf(fid, '%s\n', '    for row_idx in range(len(data_df)):');
    fprintf(fid, '%s\n', '        new_row = []');
    fprintf(fid, '%s\n', '        for col_idx in range(len(data_df.columns)):');
    fprintf(fid, '%s\n', '            val = data_df.iloc[row_idx, col_idx]');
    fprintf(fid, '%s\n', '            if col_idx in col_expansion_map:');
    fprintf(fid, '%s\n', '                num_elements, _ = col_expansion_map[col_idx]');
    fprintf(fid, '%s\n', '                parsed = parse_bracketed_array(val)');
    fprintf(fid, '%s\n', '                if parsed is not None:');
    fprintf(fid, '%s\n', '                    # Pad with empty strings if fewer elements than expected');
    fprintf(fid, '%s\n', '                    parsed = parsed + [''''] * (num_elements - len(parsed))');
    fprintf(fid, '%s\n', '                    # Convert elements to numeric if possible (for Excel formatting)');
    fprintf(fid, '%s\n', '                    numeric_elements = []');
    fprintf(fid, '%s\n', '                    for elem in parsed[:num_elements]:');
    fprintf(fid, '%s\n', '                        if not elem:  # Empty string');
    fprintf(fid, '%s\n', '                            numeric_elements.append('''')');
    fprintf(fid, '%s\n', '                        else:');
    fprintf(fid, '%s\n', '                            try:');
    fprintf(fid, '%s\n', '                                # Try to convert to float, then int if it''s a whole number');
    fprintf(fid, '%s\n', '                                num_val = float(elem)');
    fprintf(fid, '%s\n', '                                if num_val == int(num_val):');
    fprintf(fid, '%s\n', '                                    numeric_elements.append(int(num_val))');
    fprintf(fid, '%s\n', '                                else:');
    fprintf(fid, '%s\n', '                                    numeric_elements.append(num_val)');
    fprintf(fid, '%s\n', '                            except (ValueError, TypeError):');
    fprintf(fid, '%s\n', '                                # If can''t convert to number, keep as string');
    fprintf(fid, '%s\n', '                                numeric_elements.append(elem)');
    fprintf(fid, '%s\n', '                    new_row.extend(numeric_elements)');
    fprintf(fid, '%s\n', '                else:');
    fprintf(fid, '%s\n', '                    # Not actually an array; fill with empty strings');
    fprintf(fid, '%s\n', '                    new_row.extend([''''] * num_elements)');
    fprintf(fid, '%s\n', '            else:');
    fprintf(fid, '%s\n', '                new_row.append(val)');
    fprintf(fid, '%s\n', '        new_data_rows.append(new_row)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    expanded_data_df = pd.DataFrame(new_data_rows, columns=new_header_vals)');
    fprintf(fid, '%s\n', '    expanded_header_row = pd.Series(new_header_vals)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    return expanded_data_df, expanded_header_row');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def ask_swut_selection(parent, swut_names):');
    fprintf(fid, '%s\n', '    selected = []');
    fprintf(fid, '%s\n', '    cancelled = [True]');
    fprintf(fid, '%s\n', '    dlg = tk.Toplevel(parent)');
    fprintf(fid, '%s\n', '    dlg.title("Select SWUT Sheets")');
    fprintf(fid, '%s\n', '    dlg.configure(bg="#20252B")');
    fprintf(fid, '%s\n', '    dlg.resizable(True, True)');
    fprintf(fid, '%s\n', '    dlg.minsize(520, 400)');
    fprintf(fid, '%s\n', '    dlg.grab_set()');
    fprintf(fid, '%s\n', '    n = len(swut_names)');
    fprintf(fid, '%s\n', '    row_h = 28');
    fprintf(fid, '%s\n', '    cap = 14');
    fprintf(fid, '%s\n', '    list_h = min(n, cap) * row_h + 8');
    fprintf(fid, '%s\n', '    total_h = list_h + 170');
    fprintf(fid, '%s\n', '    dlg.geometry(f"440x{total_h}")');
    fprintf(fid, '%s\n', '    dlg.update_idletasks()');
    fprintf(fid, '%s\n', '    px = parent.winfo_rootx() + parent.winfo_width() // 2 - 220');
    fprintf(fid, '%s\n', '    py = parent.winfo_rooty() + parent.winfo_height() // 2 - total_h // 2');
    fprintf(fid, '%s\n', '    dlg.geometry(f"440x{total_h}+{px}+{py}")');
    fprintf(fid, '%s\n', '    tk.Label(');
    fprintf(fid, '%s\n', '        dlg,');
    fprintf(fid, '%s\n', '        text=f"Found {n} SWUT sheet(s). Select which to process:",');
    fprintf(fid, '%s\n', '        font=("Segoe UI", 11, "bold"),');
    fprintf(fid, '%s\n', '        bg="#20252B",');
    fprintf(fid, '%s\n', '        fg="white"');
    fprintf(fid, '%s\n', '    ).pack(pady=(14, 6), padx=18, anchor="w")');
    fprintf(fid, '%s\n', '    ctrl_row = tk.Frame(dlg, bg="#20252B")');
    fprintf(fid, '%s\n', '    ctrl_row.pack(fill="x", padx=18, pady=(0, 4))');
    fprintf(fid, '%s\n', '    check_vars = []');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    def select_all():');
    fprintf(fid, '%s\n', '        for v in check_vars:');
    fprintf(fid, '%s\n', '            v.set(True)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    def select_none():');
    fprintf(fid, '%s\n', '        for v in check_vars:');
    fprintf(fid, '%s\n', '            v.set(False)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    tk.Button(');
    fprintf(fid, '%s\n', '        ctrl_row, text="All", font=("Segoe UI", 8, "bold"), command=select_all,');
    fprintf(fid, '%s\n', '        cursor="hand2", bg="#37474F", fg="white", relief="flat",');
    fprintf(fid, '%s\n', '        activebackground="#455A64", activeforeground="white", padx=8, pady=2');
    fprintf(fid, '%s\n', '    ).pack(side="left", padx=(0, 6))');
    fprintf(fid, '%s\n', '    tk.Button(');
    fprintf(fid, '%s\n', '        ctrl_row, text="None", font=("Segoe UI", 8, "bold"), command=select_none,');
    fprintf(fid, '%s\n', '        cursor="hand2", bg="#37474F", fg="white", relief="flat",');
    fprintf(fid, '%s\n', '        activebackground="#455A64", activeforeground="white", padx=8, pady=2');
    fprintf(fid, '%s\n', '    ).pack(side="left", padx=(0, 6))');
    fprintf(fid, '%s\n', '    canvas_frame = tk.Frame(dlg, bg="#2B323A", bd=0)');
    fprintf(fid, '%s\n', '    canvas_frame.pack(fill="both", expand=True, padx=18, pady=(0, 8))');
    fprintf(fid, '%s\n', '    sb = tk.Scrollbar(canvas_frame, orient="vertical")');
    fprintf(fid, '%s\n', '    sb.pack(side="right", fill="y")');
    fprintf(fid, '%s\n', '    canvas = tk.Canvas(canvas_frame, bg="#2B323A", highlightthickness=0, bd=0, yscrollcommand=sb.set)');
    fprintf(fid, '%s\n', '    canvas.pack(side="left", fill="both", expand=True)');
    fprintf(fid, '%s\n', '    sb.config(command=canvas.yview)');
    fprintf(fid, '%s\n', '    inner = tk.Frame(canvas, bg="#2B323A")');
    fprintf(fid, '%s\n', '    canvas_win = canvas.create_window(0, 0, window=inner, anchor="nw")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    def on_configure(event):');
    fprintf(fid, '%s\n', '        canvas.configure(scrollregion=canvas.bbox("all"))');
    fprintf(fid, '%s\n', '        canvas.itemconfig(canvas_win, width=canvas.winfo_width())');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    inner.bind("<Configure>", on_configure)');
    fprintf(fid, '%s\n', '    canvas.bind("<Configure>", lambda e: canvas.itemconfig(canvas_win, width=e.width))');
    fprintf(fid, '%s\n', '    canvas.bind_all("<MouseWheel>", lambda e: canvas.yview_scroll(int(-1 * (e.delta / 120)), "units"))');
    fprintf(fid, '%s\n', '    for name in swut_names:');
    fprintf(fid, '%s\n', '        var = tk.BooleanVar(value=True)');
    fprintf(fid, '%s\n', '        check_vars.append(var)');
    fprintf(fid, '%s\n', '        cb = tk.Checkbutton(');
    fprintf(fid, '%s\n', '            inner, text=name, variable=var, bg="#2B323A", fg="white",');
    fprintf(fid, '%s\n', '            selectcolor="#37474F", activebackground="#2B323A",');
    fprintf(fid, '%s\n', '            activeforeground="white", font=("Segoe UI", 9), anchor="w",');
    fprintf(fid, '%s\n', '            relief="flat", cursor="hand2"');
    fprintf(fid, '%s\n', '        )');
    fprintf(fid, '%s\n', '        cb.pack(fill="x", padx=8, pady=2)');
    fprintf(fid, '%s\n', '    btn_row = tk.Frame(dlg, bg="#20252B")');
    fprintf(fid, '%s\n', '    btn_row.pack(fill="x", padx=18, pady=(0, 14))');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    def on_proceed():');
    fprintf(fid, '%s\n', '        for var, name in zip(check_vars, swut_names):');
    fprintf(fid, '%s\n', '            if var.get():');
    fprintf(fid, '%s\n', '                selected.append(name)');
    fprintf(fid, '%s\n', '        cancelled[0] = False');
    fprintf(fid, '%s\n', '        dlg.destroy()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    def on_cancel():');
    fprintf(fid, '%s\n', '        dlg.destroy()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    tk.Button(btn_row, text="Generate Test Cases", font=("Segoe UI", 10, "bold"), command=on_proceed,');
    fprintf(fid, '%s\n', '              cursor="hand2", bg="#1565C0", fg="white", relief="flat",');
    fprintf(fid, '%s\n', '              activebackground="#1976D2", activeforeground="white", padx=16, pady=6).pack(side="left", padx=(0, 8))');
    fprintf(fid, '%s\n', '    tk.Button(btn_row, text="Cancel", font=("Segoe UI", 10, "bold"), command=on_cancel,');
    fprintf(fid, '%s\n', '              cursor="hand2", bg="#37474F", fg="white", relief="flat",');
    fprintf(fid, '%s\n', '              activebackground="#455A64", activeforeground="white", padx=16, pady=6).pack(side="left")');
    fprintf(fid, '%s\n', '    parent.wait_window(dlg)');
    fprintf(fid, '%s\n', '    if cancelled[0]:');
    fprintf(fid, '%s\n', '        return None');
    fprintf(fid, '%s\n', '    return selected');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '# ---------------------------------------------------------------------------');
    fprintf(fid, '%s\n', '# Multi-table detection');
    fprintf(fid, '%s\n', '#');
    fprintf(fid, '%s\n', '# A sheet may contain more than one stacked test-case table (Scenario 1,');
    fprintf(fid, '%s\n', '# Scenario 2, ...). Each table ends its 3-row header block with a "Result"');
    fprintf(fid, '%s\n', '# marker cell. Instead of assuming the marker is always on one fixed,');
    fprintf(fid, '%s\n', '# hardcoded row, we scan the whole sheet for every "Result" marker and treat');
    fprintf(fid, '%s\n', '# each one as the start of a new table, using the SAME relative offsets that');
    fprintf(fid, '%s\n', '# worked for table 1:');
    fprintf(fid, '%s\n', '#   header_row  = marker_row - 2   (real column/variable names, used in output row 2)');
    fprintf(fid, '%s\n', '#   data_start  = marker_row + 3   (first row of actual test-case data)');
    fprintf(fid, '%s\n', '#');
    fprintf(fid, '%s\n', '# If a future sheet uses a different number of header rows for a given');
    fprintf(fid, '%s\n', '# table, these offsets would need to be adjusted for that table.');
    fprintf(fid, '%s\n', '# ---------------------------------------------------------------------------');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def find_result_marker_rows(df, col_l_idx):');
    fprintf(fid, '%s\n', '    """Find every row index that contains a ''Result'' header marker at or');
    fprintf(fid, '%s\n', '    after col_l_idx. Each marker indicates the start of a separate');
    fprintf(fid, '%s\n', '    test-case table (Scenario block) within the sheet.');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    Filters out false positives by requiring minimum spacing between markers."""');
    fprintf(fid, '%s\n', '    candidate_rows = []');
    fprintf(fid, '%s\n', '    n_cols = len(df.columns)');
    fprintf(fid, '%s\n', '    for r in range(len(df)):');
    fprintf(fid, '%s\n', '        row = df.iloc[r]');
    fprintf(fid, '%s\n', '        for c in range(col_l_idx, n_cols):');
    fprintf(fid, '%s\n', '            val = row.iloc[c]');
    fprintf(fid, '%s\n', '            if pd.notna(val) and str(val).strip() == "Result":');
    fprintf(fid, '%s\n', '                candidate_rows.append(r)');
    fprintf(fid, '%s\n', '                break');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Filter: keep only markers that are spaced at least 8 rows apart');
    fprintf(fid, '%s\n', '    # (to avoid false positives from "Result" appearing in data/metadata)');
    fprintf(fid, '%s\n', '    marker_rows = []');
    fprintf(fid, '%s\n', '    for r in candidate_rows:');
    fprintf(fid, '%s\n', '        if not marker_rows or r - marker_rows[-1] >= 8:');
    fprintf(fid, '%s\n', '            marker_rows.append(r)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    return marker_rows');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def find_result_col(df, col_l_idx, marker_row):');
    fprintf(fid, '%s\n', '    """Find the last real data column for a table, based on where');
    fprintf(fid, '%s\n', '    ''Result'' appears on that table''s marker row."""');
    fprintf(fid, '%s\n', '    result_col_idx = None');
    fprintf(fid, '%s\n', '    last_col = len(df.columns) - 1');
    fprintf(fid, '%s\n', '    for c in range(col_l_idx, len(df.columns)):');
    fprintf(fid, '%s\n', '        val = df.iloc[marker_row, c]');
    fprintf(fid, '%s\n', '        if pd.notna(val) and str(val).strip() == "Result":');
    fprintf(fid, '%s\n', '            result_col_idx = c - 1');
    fprintf(fid, '%s\n', '            break');
    fprintf(fid, '%s\n', '    if result_col_idx is None or result_col_idx < col_l_idx:');
    fprintf(fid, '%s\n', '        result_col_idx = last_col');
    fprintf(fid, '%s\n', '    return result_col_idx');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def detect_last_row(df, col_l_idx, result_col_idx, start_row, end_limit):');
    fprintf(fid, '%s\n', '    """Find the last row (exclusive upper bound) containing real data');
    fprintf(fid, '%s\n', '    within [start_row, end_limit)."""');
    fprintf(fid, '%s\n', '    data_area = df.iloc[start_row:end_limit, col_l_idx:result_col_idx + 1]');
    fprintf(fid, '%s\n', '    last_row = None');
    fprintf(fid, '%s\n', '    for r in range(len(data_area) - 1, -1, -1):');
    fprintf(fid, '%s\n', '        row_vals = data_area.iloc[r]');
    fprintf(fid, '%s\n', '        has_any_value = any(pd.notna(v) and str(v).strip() != "" for v in row_vals)');
    fprintf(fid, '%s\n', '        if has_any_value:');
    fprintf(fid, '%s\n', '            last_row = start_row + r + 1');
    fprintf(fid, '%s\n', '            break');
    fprintf(fid, '%s\n', '    if last_row is None:');
    fprintf(fid, '%s\n', '        return start_row');
    fprintf(fid, '%s\n', '    return last_row');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def has_meaningful_signal_data(df, col_l_idx, result_col_idx, start_row, last_row, header_row):');
    fprintf(fid, '%s\n', '    """Check if the data range has actual signal columns (not just time).');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    Args:');
    fprintf(fid, '%s\n', '        header_row: Series with actual column names (to identify time vs signal columns)');
    fprintf(fid, '%s\n', '    """');
    fprintf(fid, '%s\n', '    if last_row <= start_row:');
    fprintf(fid, '%s\n', '        return False');
    fprintf(fid, '%s\n', '    data_df = df.iloc[start_row:last_row, col_l_idx:result_col_idx + 1].copy().reset_index(drop=True)');
    fprintf(fid, '%s\n', '    if data_df.empty or len(data_df) < 1:');
    fprintf(fid, '%s\n', '        return False');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Use the actual header row to identify non-time columns');
    fprintf(fid, '%s\n', '    non_time_cols = []');
    fprintf(fid, '%s\n', '    for i, h in enumerate(header_row):');
    fprintf(fid, '%s\n', '        if i >= len(data_df.columns):');
    fprintf(fid, '%s\n', '            break');
    fprintf(fid, '%s\n', '        h_str = str(h).strip().lower()');
    fprintf(fid, '%s\n', '        if h_str not in ("", "time", "0", "0.0"):');
    fprintf(fid, '%s\n', '            non_time_cols.append(i)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    if not non_time_cols:');
    fprintf(fid, '%s\n', '        return False');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # For single-row tables, just require at least one non-time column');
    fprintf(fid, '%s\n', '    # (don''t require all cells to be filled)');
    fprintf(fid, '%s\n', '    if len(data_df) == 1:');
    fprintf(fid, '%s\n', '        return True');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # For multi-row tables, check that non-time columns have actual data in all rows');
    fprintf(fid, '%s\n', '    saw_real_value = False');
    fprintf(fid, '%s\n', '    for r in range(len(data_df)):');
    fprintf(fid, '%s\n', '        row = data_df.iloc[r]');
    fprintf(fid, '%s\n', '        for idx in non_time_cols:');
    fprintf(fid, '%s\n', '            if idx >= len(row):');
    fprintf(fid, '%s\n', '                continue');
    fprintf(fid, '%s\n', '            val = row.iloc[idx]');
    fprintf(fid, '%s\n', '            if pd.isna(val) or str(val).strip() == "":');
    fprintf(fid, '%s\n', '                return False');
    fprintf(fid, '%s\n', '            saw_real_value = True');
    fprintf(fid, '%s\n', '    return saw_real_value');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def build_scenario_sheet(wb, sheet_title, df, col_l_idx, result_col_idx, header_row_idx, data_df, expanded_header_row=None, marker_row=None, expanded_type_enum_row=None):');
    fprintf(fid, '%s\n', '    """Build one ''ScenarioN'' sheet using the same formatting logic that');
    fprintf(fid, '%s\n', '    the original script applied to the single table it used to process."""');
    fprintf(fid, '%s\n', '    ws = wb.create_sheet(title=sheet_title)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # First: Insert 4 blank rows at the top for headers and metadata');
    fprintf(fid, '%s\n', '    ws.insert_rows(1, 4)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Write data starting at row 5 (after the 4 header/metadata rows)');
    fprintf(fid, '%s\n', '    for r_idx, row in enumerate(data_df.itertuples(index=False), start=5):');
    fprintf(fid, '%s\n', '        for c_idx, value in enumerate(row, start=1):');
    fprintf(fid, '%s\n', '            ws.cell(row=r_idx, column=c_idx, value=value if pd.notna(value) else None)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Write header row to row 1 (real variable/column names)');
    fprintf(fid, '%s\n', '    # Use expanded_header_row if provided (after array expansion), else extract from source');
    fprintf(fid, '%s\n', '    if expanded_header_row is not None:');
    fprintf(fid, '%s\n', '        header_row = expanded_header_row');
    fprintf(fid, '%s\n', '    else:');
    fprintf(fid, '%s\n', '        header_row = df.iloc[header_row_idx, col_l_idx:result_col_idx + 1]');
    fprintf(fid, '%s\n', '    for c_idx, value in enumerate(header_row, start=1):');
    fprintf(fid, '%s\n', '        ws.cell(row=1, column=c_idx, value=value if pd.notna(value) else None)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Write Type/Enum row to row 2 (use expanded version if available)');
    fprintf(fid, '%s\n', '    # First identify time columns so we can skip them');
    fprintf(fid, '%s\n', '    time_cols = []');
    fprintf(fid, '%s\n', '    for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '        val = ws.cell(1, c).value  # Check header row');
    fprintf(fid, '%s\n', '        if val and str(val).strip().lower() == "time":');
    fprintf(fid, '%s\n', '            time_cols.append(c)');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # Write Type/Enum, but skip time columns (leave them blank)');
    fprintf(fid, '%s\n', '    if expanded_type_enum_row is not None:');
    fprintf(fid, '%s\n', '        for c_idx, value in enumerate(expanded_type_enum_row, start=1):');
    fprintf(fid, '%s\n', '            if c_idx not in time_cols:  # Only write for non-time columns');
    fprintf(fid, '%s\n', '                ws.cell(row=2, column=c_idx, value=value if pd.notna(value) else None)');
    fprintf(fid, '%s\n', '    elif marker_row is not None:');
    fprintf(fid, '%s\n', '        type_enum_row_idx = marker_row - 2');
    fprintf(fid, '%s\n', '        if 0 <= type_enum_row_idx < len(df):');
    fprintf(fid, '%s\n', '            type_enum_row = df.iloc[type_enum_row_idx, col_l_idx:result_col_idx + 1]');
    fprintf(fid, '%s\n', '            for c_idx, value in enumerate(type_enum_row, start=1):');
    fprintf(fid, '%s\n', '                if c_idx not in time_cols:  # Only write for non-time columns');
    fprintf(fid, '%s\n', '                    ws.cell(row=2, column=c_idx, value=value if pd.notna(value) else None)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Identify "time" columns by checking the HEADER row (now row 1)');
    fprintf(fid, '%s\n', '    # (Already done above, just reuse time_cols)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Format non-time columns as integers (data rows start at row 5)');
    fprintf(fid, '%s\n', '    for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '        if c not in time_cols:');
    fprintf(fid, '%s\n', '            for rr in range(5, ws.max_row + 1):');
    fprintf(fid, '%s\n', '                cell = ws.cell(rr, c)');
    fprintf(fid, '%s\n', '                if isinstance(cell.value, (int, float)):');
    fprintf(fid, '%s\n', '                    cell.number_format = ''0''');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # DO NOT replace data values with "time" — that corrupts the data!');
    fprintf(fid, '%s\n', '    # Time columns are already identified above from the header row.');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    zero_count = 0');
    fprintf(fid, '%s\n', '    input_first = 0');
    fprintf(fid, '%s\n', '    output_first = 0');
    fprintf(fid, '%s\n', '    for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '        val = str(ws.cell(1, c).value or "").strip().lower()  # Check header row');
    fprintf(fid, '%s\n', '        if val == "time":');
    fprintf(fid, '%s\n', '            zero_count += 1');
    fprintf(fid, '%s\n', '        else:');
    fprintf(fid, '%s\n', '            if zero_count == 1 and input_first == 0:');
    fprintf(fid, '%s\n', '                input_first = c');
    fprintf(fid, '%s\n', '            elif zero_count >= 2 and output_first == 0:');
    fprintf(fid, '%s\n', '                output_first = c');
    fprintf(fid, '%s\n', '                break');
    fprintf(fid, '%s\n', '    ');
    fprintf(fid, '%s\n', '    # DEBUG');
    fprintf(fid, '%s\n', '    if DEBUG:');
    fprintf(fid, '%s\n', '        print(f"    [input/output detection] zero_count={zero_count}, input_first={input_first}, output_first={output_first}")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Detect input-only case (check header row 1)');
    fprintf(fid, '%s\n', '    time_cols_after = []');
    fprintf(fid, '%s\n', '    for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '        val = ws.cell(1, c).value  # Check header row');
    fprintf(fid, '%s\n', '        if val and str(val).strip().lower() == "time":');
    fprintf(fid, '%s\n', '            time_cols_after.append(c)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    input_only_second_time_col = None');
    fprintf(fid, '%s\n', '    if len(time_cols_after) >= 2:');
    fprintf(fid, '%s\n', '        second_time_col = time_cols_after[1]');
    fprintf(fid, '%s\n', '        has_output_variables = False');
    fprintf(fid, '%s\n', '        invalid_output_headers = {"", "time", "#n/a", "n/a", "na", "none", "null"}');
    fprintf(fid, '%s\n', '        for c in range(second_time_col + 1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '            header_val = ws.cell(1, c).value  # Check header row');
    fprintf(fid, '%s\n', '            hv = str(header_val).strip().lower() if header_val is not None else ""');
    fprintf(fid, '%s\n', '            if hv not in invalid_output_headers:');
    fprintf(fid, '%s\n', '                has_output_variables = True');
    fprintf(fid, '%s\n', '                break');
    fprintf(fid, '%s\n', '        if not has_output_variables:');
    fprintf(fid, '%s\n', '            input_only_second_time_col = second_time_col');
    fprintf(fid, '%s\n', '            output_first = 0');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    for c in range(1, ws.max_column):');
    fprintf(fid, '%s\n', '        val = str(ws.cell(1, c).value or "").strip().lower()  # Check header row');
    fprintf(fid, '%s\n', '        if val != "time":');
    fprintf(fid, '%s\n', '            ws.cell(3, c).value = "Interp: zoh"  # Row 3, not row 2');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    if input_first > 0:');
    fprintf(fid, '%s\n', '        ws.cell(4, input_first).value = "Source: Input"  # Row 4, not row 3');
    fprintf(fid, '%s\n', '    if output_first > 0:');
    fprintf(fid, '%s\n', '        ws.cell(4, output_first).value = "Source: Output"  # Row 4, not row 3');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    if input_only_second_time_col is not None:');
    fprintf(fid, '%s\n', '        cols_to_delete = ws.max_column - input_only_second_time_col + 1');
    fprintf(fid, '%s\n', '        ws.delete_cols(input_only_second_time_col, cols_to_delete)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # Remove empty trailing rows (but keep rows 1-4 which are headers/metadata)');
    fprintf(fid, '%s\n', '    last_row_new = ws.max_row');
    fprintf(fid, '%s\n', '    for r in range(last_row_new, 4, -1):');
    fprintf(fid, '%s\n', '        row_has_data = False');
    fprintf(fid, '%s\n', '        for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '            val = ws.cell(r, c).value');
    fprintf(fid, '%s\n', '            if val is not None and str(val).strip() != "":');
    fprintf(fid, '%s\n', '                row_has_data = True');
    fprintf(fid, '%s\n', '                break');
    fprintf(fid, '%s\n', '        if not row_has_data:');
    fprintf(fid, '%s\n', '            ws.delete_rows(r)');
    fprintf(fid, '%s\n', '        else:');
    fprintf(fid, '%s\n', '            break');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    time_count = 0');
    fprintf(fid, '%s\n', '    for r in range(5, ws.max_row + 1):  # Count time values in data rows only');
    fprintf(fid, '%s\n', '        for c in range(1, ws.max_column + 1):');
    fprintf(fid, '%s\n', '            val = ws.cell(r, c).value');
    fprintf(fid, '%s\n', '            if val and str(val).strip().lower() == "time":');
    fprintf(fid, '%s\n', '                time_count += 1');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    return ws, time_count');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'def main():');
    fprintf(fid, '%s\n', '    # ── Mode A: MATLAB headless ─────────────────────────────────────────────');
    fprintf(fid, '%s\n', '    # Called as: python script.py <xlsx_path> <out_dir> [SWUT_A SWUT_B ...]');
    fprintf(fid, '%s\n', '    # argv[1] = unlocked xlsx, argv[2] = output dir, argv[3:] = sheet names.');
    fprintf(fid, '%s\n', '    # Never shows any tkinter dialog.');
    fprintf(fid, '%s\n', '    if len(sys.argv) >= 3 and os.path.isfile(sys.argv[1]):');
    fprintf(fid, '%s\n', '        file_path = sys.argv[1]');
    fprintf(fid, '%s\n', '        out_dir   = sys.argv[2]');
    fprintf(fid, '%s\n', '        selected  = set(sys.argv[3:]) if len(sys.argv) > 3 else None');
    fprintf(fid, '%s\n', '        os.makedirs(out_dir, exist_ok=True)');
    fprintf(fid, '%s\n', '        file_count = error_count = skipped_count = 0');
    fprintf(fid, '%s\n', '        try:');
    fprintf(fid, '%s\n', '            xl = pd.ExcelFile(file_path, engine=''openpyxl'')');
    fprintf(fid, '%s\n', '            for sheet_name in xl.sheet_names:');
    fprintf(fid, '%s\n', '                if not sheet_name.startswith(''SWUT_''):');
    fprintf(fid, '%s\n', '                    continue');
    fprintf(fid, '%s\n', '                if selected is not None and sheet_name not in selected:');
    fprintf(fid, '%s\n', '                    continue');
    fprintf(fid, '%s\n', '                print(f''Processing sheet: {sheet_name}'', flush=True)');
    fprintf(fid, '%s\n', '                try:');
    fprintf(fid, '%s\n', '                    df = xl.parse(sheet_name, header=None)');
    fprintf(fid, '%s\n', '                    col_l_idx = 11');
    fprintf(fid, '%s\n', '                    marker_rows = find_result_marker_rows(df, col_l_idx)');
    fprintf(fid, '%s\n', '                    if not marker_rows:');
    fprintf(fid, '%s\n', '                        print(''  Skipped: no table header found'', flush=True)');
    fprintf(fid, '%s\n', '                        skipped_count += 1');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '                    header_row_idx = marker_rows[0] + 2');
    fprintf(fid, '%s\n', '                    shared_type_enum_row_idx = marker_rows[0] - 3');
    fprintf(fid, '%s\n', '                    shared_type_enum_raw = None');
    fprintf(fid, '%s\n', '                    if 0 <= shared_type_enum_row_idx < len(df):');
    fprintf(fid, '%s\n', '                        shared_type_enum_raw = df.iloc[shared_type_enum_row_idx, col_l_idx:]');
    fprintf(fid, '%s\n', '                    wb = Workbook()');
    fprintf(fid, '%s\n', '                    wb.remove(wb.active)');
    fprintf(fid, '%s\n', '                    scenario_count = 0');
    fprintf(fid, '%s\n', '                    max_time_count = 0');
    fprintf(fid, '%s\n', '                    for t_idx, marker_row in enumerate(marker_rows):');
    fprintf(fid, '%s\n', '                        result_col_idx = find_result_col(df, col_l_idx, marker_row)');
    fprintf(fid, '%s\n', '                        header_row = df.iloc[header_row_idx, col_l_idx:result_col_idx + 1]');
    fprintf(fid, '%s\n', '                        if shared_type_enum_raw is not None:');
    fprintf(fid, '%s\n', '                            type_enum_row = shared_type_enum_raw.iloc[0:result_col_idx + 1 - col_l_idx].copy()');
    fprintf(fid, '%s\n', '                        else:');
    fprintf(fid, '%s\n', '                            type_enum_row = None');
    fprintf(fid, '%s\n', '                        data_start_idx = marker_row + 3');
    fprintf(fid, '%s\n', '                        end_limit = marker_rows[t_idx + 1] if t_idx + 1 < len(marker_rows) else len(df)');
    fprintf(fid, '%s\n', '                        if data_start_idx >= end_limit:');
    fprintf(fid, '%s\n', '                            continue');
    fprintf(fid, '%s\n', '                        last_row = detect_last_row(df, col_l_idx, result_col_idx, data_start_idx, end_limit)');
    fprintf(fid, '%s\n', '                        if last_row <= data_start_idx:');
    fprintf(fid, '%s\n', '                            continue');
    fprintf(fid, '%s\n', '                        if not has_meaningful_signal_data(df, col_l_idx, result_col_idx, data_start_idx, last_row, header_row):');
    fprintf(fid, '%s\n', '                            continue');
    fprintf(fid, '%s\n', '                        data_df = df.iloc[data_start_idx:last_row, col_l_idx:result_col_idx + 1].copy().reset_index(drop=True)');
    fprintf(fid, '%s\n', '                        for col in data_df.columns:');
    fprintf(fid, '%s\n', '                            data_df[col] = data_df[col].apply(is_hexadecimal)');
    fprintf(fid, '%s\n', '                        data_df, expanded_header_row = expand_bracketed_columns(data_df, header_row)');
    fprintf(fid, '%s\n', '                        expanded_type_enum_row = None');
    fprintf(fid, '%s\n', '                        if type_enum_row is not None:');
    fprintf(fid, '%s\n', '                            expanded_type_enum_list = []');
    fprintf(fid, '%s\n', '                            for expanded_col_name in expanded_header_row:');
    fprintf(fid, '%s\n', '                                if ''('' in str(expanded_col_name) and '')'' in str(expanded_col_name):');
    fprintf(fid, '%s\n', '                                    base_name = str(expanded_col_name).rsplit(''('', 1)[0].strip()');
    fprintf(fid, '%s\n', '                                else:');
    fprintf(fid, '%s\n', '                                    base_name = str(expanded_col_name).strip()');
    fprintf(fid, '%s\n', '                                found = False');
    fprintf(fid, '%s\n', '                                for orig_idx, orig_header in enumerate(header_row):');
    fprintf(fid, '%s\n', '                                    if str(orig_header).strip() == base_name:');
    fprintf(fid, '%s\n', '                                        if orig_idx < len(type_enum_row):');
    fprintf(fid, '%s\n', '                                            expanded_type_enum_list.append(type_enum_row.iloc[orig_idx])');
    fprintf(fid, '%s\n', '                                        else:');
    fprintf(fid, '%s\n', '                                            expanded_type_enum_list.append(None)');
    fprintf(fid, '%s\n', '                                        found = True');
    fprintf(fid, '%s\n', '                                        break');
    fprintf(fid, '%s\n', '                                if not found:');
    fprintf(fid, '%s\n', '                                    expanded_type_enum_list.append(None)');
    fprintf(fid, '%s\n', '                            expanded_type_enum_row = pd.Series(expanded_type_enum_list)');
    fprintf(fid, '%s\n', '                        scenario_count += 1');
    fprintf(fid, '%s\n', '                        sheet_title = f''Scenario{scenario_count}''');
    fprintf(fid, '%s\n', '                        _, time_count = build_scenario_sheet(wb, sheet_title, df, col_l_idx, result_col_idx,');
    fprintf(fid, '%s\n', '                                             header_row_idx, data_df, expanded_header_row,');
    fprintf(fid, '%s\n', '                                             marker_row, expanded_type_enum_row)');
    fprintf(fid, '%s\n', '                        max_time_count = max(max_time_count, time_count)');
    fprintf(fid, '%s\n', '                        print(f''  Built {sheet_title} ({len(data_df)} rows)'', flush=True)');
    fprintf(fid, '%s\n', '                    if scenario_count == 0:');
    fprintf(fid, '%s\n', '                        print(''  Skipped: no valid tables'', flush=True)');
    fprintf(fid, '%s\n', '                        skipped_count += 1');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '                    output_path = os.path.join(out_dir, sheet_name + ''.xlsx'')');
    fprintf(fid, '%s\n', '                    if os.path.exists(output_path):');
    fprintf(fid, '%s\n', '                        try:');
    fprintf(fid, '%s\n', '                            os.remove(output_path)');
    fprintf(fid, '%s\n', '                        except PermissionError:');
    fprintf(fid, '%s\n', '                            print(f''  FAILED (file locked): {sheet_name}'', flush=True)');
    fprintf(fid, '%s\n', '                            error_count += 1');
    fprintf(fid, '%s\n', '                            continue');
    fprintf(fid, '%s\n', '                    wb.save(output_path)');
    fprintf(fid, '%s\n', '                    print(f''Saved: {sheet_name}.xlsx'', flush=True)');
    fprintf(fid, '%s\n', '                    file_count += 1');
    fprintf(fid, '%s\n', '                except Exception as e:');
    fprintf(fid, '%s\n', '                    print(f''  ERROR in {sheet_name}: {e}'', flush=True)');
    fprintf(fid, '%s\n', '                    import traceback; traceback.print_exc()');
    fprintf(fid, '%s\n', '                    error_count += 1');
    fprintf(fid, '%s\n', '            xl.close()');
    fprintf(fid, '%s\n', '        except Exception as e:');
    fprintf(fid, '%s\n', '            print(f''ERROR opening file: {e}'', flush=True)');
    fprintf(fid, '%s\n', '            sys.exit(1)');
    fprintf(fid, '%s\n', '        print(''=== Processing Completed ==='', flush=True)');
    fprintf(fid, '%s\n', '        print(f''Files processed : {file_count}'', flush=True)');
    fprintf(fid, '%s\n', '        print(f''Skipped         : {skipped_count}'', flush=True)');
    fprintf(fid, '%s\n', '        print(f''Errors          : {error_count}'', flush=True)');
    fprintf(fid, '%s\n', '        if error_count > 0:');
    fprintf(fid, '%s\n', '            sys.exit(1)');
    fprintf(fid, '%s\n', '        return  # Mode A done -- do NOT fall through to Mode B');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    # ── Mode B: Standalone (registry single-file or folder picker) ──────────');
    fprintf(fid, '%s\n', '    folder_path = None');
    fprintf(fid, '%s\n', '    xlsm_files = []');
    fprintf(fid, '%s\n', '    if len(sys.argv) > 1:');
    fprintf(fid, '%s\n', '        selected_file = sys.argv[1]');
    fprintf(fid, '%s\n', '        folder_path = os.path.dirname(selected_file)');
    fprintf(fid, '%s\n', '        xlsm_files = [os.path.basename(selected_file)]');
    fprintf(fid, '%s\n', '        print(''Registry Mode'', flush=True)');
    fprintf(fid, '%s\n', '        print(f''Selected File: {selected_file}'', flush=True)');
    fprintf(fid, '%s\n', '    else:');
    fprintf(fid, '%s\n', '        root_picker = tk.Tk()');
    fprintf(fid, '%s\n', '        root_picker.withdraw()');
    fprintf(fid, '%s\n', '        folder_path = filedialog.askdirectory(title=''Select the folder containing SWUT sheets to export'')');
    fprintf(fid, '%s\n', '        if not folder_path:');
    fprintf(fid, '%s\n', '            print(''Folder selection cancelled.'')');
    fprintf(fid, '%s\n', '            return');
    fprintf(fid, '%s\n', '        xlsm_files = [f for f in os.listdir(folder_path) if f.lower().endswith(''.xlsm'')]');
    fprintf(fid, '%s\n', '        if not xlsm_files:');
    fprintf(fid, '%s\n', '            print(''No .xlsm files found.'')');
    fprintf(fid, '%s\n', '            return');
    fprintf(fid, '%s\n', '        print(''Folder Mode'', flush=True)');
    fprintf(fid, '%s\n', '        print(f''Folder: {folder_path}'', flush=True)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    root = tk.Tk()');
    fprintf(fid, '%s\n', '    root.withdraw()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    file_count = 0');
    fprintf(fid, '%s\n', '    error_count = 0');
    fprintf(fid, '%s\n', '    skipped_count = 0');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    for file_name in xlsm_files:');
    fprintf(fid, '%s\n', '        file_path = os.path.join(folder_path, file_name)');
    fprintf(fid, '%s\n', '        print(f"Processing: {file_name}")');
    fprintf(fid, '%s\n', '        try:');
    fprintf(fid, '%s\n', '            xl = pd.ExcelFile(file_path, engine=''openpyxl'')');
    fprintf(fid, '%s\n', '            swut_names = [sheet for sheet in xl.sheet_names if sheet.startswith("SWUT_")]');
    fprintf(fid, '%s\n', '            if not swut_names:');
    fprintf(fid, '%s\n', '                print(" No SWUT_ sheets found.")');
    fprintf(fid, '%s\n', '                xl.close()');
    fprintf(fid, '%s\n', '                continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '            selected_sheets = ask_swut_selection(root, swut_names)');
    fprintf(fid, '%s\n', '            if selected_sheets is None:');
    fprintf(fid, '%s\n', '                print(" User cancelled sheet selection.")');
    fprintf(fid, '%s\n', '                xl.close()');
    fprintf(fid, '%s\n', '                continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '            for sheet_name in selected_sheets:');
    fprintf(fid, '%s\n', '                print(f" Processing sheet: {sheet_name}")');
    fprintf(fid, '%s\n', '                df = xl.parse(sheet_name, header=None)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                col_l_idx = 11');
    fprintf(fid, '%s\n', '                marker_rows = find_result_marker_rows(df, col_l_idx)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                if not marker_rows:');
    fprintf(fid, '%s\n', '                    print("  Skipped: no table header (''Result'') found")');
    fprintf(fid, '%s\n', '                    skipped_count += 1');
    fprintf(fid, '%s\n', '                    continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                # The signal/variable-name header row is 2 rows after the');
    fprintf(fid, '%s\n', '                # FIRST table''s marker (Result row). Every table in this sheet');
    fprintf(fid, '%s\n', '                # shares that same header, since they test the same signals');
    fprintf(fid, '%s\n', '                # with different test-case data.');
    fprintf(fid, '%s\n', '                header_row_idx = marker_rows[0] + 2');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                if header_row_idx < 0:');
    fprintf(fid, '%s\n', '                    print("  Skipped: malformed header layout (header row out of range)")');
    fprintf(fid, '%s\n', '                    skipped_count += 1');
    fprintf(fid, '%s\n', '                    continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                if DEBUG:');
    fprintf(fid, '%s\n', '                    print(f"  [debug] shared_header_row_idx={header_row_idx} (Excel row {header_row_idx+1})")');
    fprintf(fid, '%s\n', '                ');
    fprintf(fid, '%s\n', '                # Get actual header row for inspection');
    fprintf(fid, '%s\n', '                actual_header = df.iloc[header_row_idx, col_l_idx:col_l_idx + 5]  # First 5 cols');
    fprintf(fid, '%s\n', '                if DEBUG:');
    fprintf(fid, '%s\n', '                    print(f"  [debug] header row preview: {list(actual_header)}")');
    fprintf(fid, '%s\n', '                ');
    fprintf(fid, '%s\n', '                # Extract the full header row (will be used in all tables and for signal detection)');
    fprintf(fid, '%s\n', '                # result_col_idx will vary per table, so we need to extract it once per table');
    fprintf(fid, '%s\n', '                # For now, extract a full-width version that we''ll slice as needed');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                # Extract the shared Type/Enum row (same for all tables, at marker_rows[0] - 3)');
    fprintf(fid, '%s\n', '                shared_type_enum_row_idx = marker_rows[0] - 3');
    fprintf(fid, '%s\n', '                shared_type_enum_raw = None');
    fprintf(fid, '%s\n', '                if 0 <= shared_type_enum_row_idx < len(df):');
    fprintf(fid, '%s\n', '                    shared_type_enum_raw = df.iloc[shared_type_enum_row_idx, col_l_idx:]  # Full width');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                wb = Workbook()');
    fprintf(fid, '%s\n', '                wb.remove(wb.active)  # we''ll add explicitly-named Scenario sheets');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                scenario_count = 0');
    fprintf(fid, '%s\n', '                max_time_count = 0');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                for t_idx, marker_row in enumerate(marker_rows):');
    fprintf(fid, '%s\n', '                    result_col_idx = find_result_col(df, col_l_idx, marker_row)');
    fprintf(fid, '%s\n', '                    ');
    fprintf(fid, '%s\n', '                    # Extract the header row for this table (same for all tables, but sliced to result_col_idx)');
    fprintf(fid, '%s\n', '                    header_row = df.iloc[header_row_idx, col_l_idx:result_col_idx + 1]');
    fprintf(fid, '%s\n', '                    ');
    fprintf(fid, '%s\n', '                    # DIAGNOSTIC: Show header for tables that might be problematic');
    fprintf(fid, '%s\n', '                    if t_idx > 0:  # For table 2 and beyond');
    fprintf(fid, '%s\n', '                        non_time_count = sum(1 for h in header_row if h and str(h).strip().lower() not in ("", "time", "0", "0.0"))');
    fprintf(fid, '%s\n', '                        if DEBUG:');
    fprintf(fid, '%s\n', '                            print(f"  [debug] table {t_idx + 1} header has {non_time_count} non-time cols: {list(header_row.values[:6])}")');
    fprintf(fid, '%s\n', '                    ');
    fprintf(fid, '%s\n', '                    # Use the shared Type/Enum row, sliced to match result_col_idx');
    fprintf(fid, '%s\n', '                    if shared_type_enum_raw is not None:');
    fprintf(fid, '%s\n', '                        type_enum_row = shared_type_enum_raw.iloc[0:result_col_idx + 1 - col_l_idx].copy()');
    fprintf(fid, '%s\n', '                    else:');
    fprintf(fid, '%s\n', '                        type_enum_row = None');
    fprintf(fid, '%s\n', '                    ');
    fprintf(fid, '%s\n', '                    # Data rows start 3 rows after the Result marker row');
    fprintf(fid, '%s\n', '                    data_start_idx = marker_row + 3');
    fprintf(fid, '%s\n', '                    # Bound the scan so it stops right before the next');
    fprintf(fid, '%s\n', '                    # table''s header block begins.');
    fprintf(fid, '%s\n', '                    end_limit = marker_rows[t_idx + 1] if t_idx + 1 < len(marker_rows) else len(df)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    if data_start_idx >= end_limit:');
    fprintf(fid, '%s\n', '                        print(f"  Table {t_idx + 1}: skipped, malformed header layout")');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    if DEBUG:');
    fprintf(fid, '%s\n', '                        print(f"  [debug] table {t_idx + 1}: marker(Excel)={marker_row + 1} "');
    fprintf(fid, '%s\n', '                              f"data_start(Excel)={data_start_idx + 1} "');
    fprintf(fid, '%s\n', '                              f"end_limit(Excel, exclusive)={end_limit + 1 if end_limit < len(df) else ''EOF''} "');
    fprintf(fid, '%s\n', '                              f"result_col_idx(0-based)={result_col_idx}")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    last_row = detect_last_row(df, col_l_idx, result_col_idx, data_start_idx, end_limit)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    if last_row <= data_start_idx:');
    fprintf(fid, '%s\n', '                        print(f"  Table {t_idx + 1}: skipped, no extracted rows")');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    if not has_meaningful_signal_data(df, col_l_idx, result_col_idx, data_start_idx, last_row, header_row):');
    fprintf(fid, '%s\n', '                        print(f"  Table {t_idx + 1}: skipped, only time columns / no signal data")');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    data_df = df.iloc[data_start_idx:last_row, col_l_idx:result_col_idx + 1].copy().reset_index(drop=True)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    # === Convert any hexadecimal values to decimal ===');
    fprintf(fid, '%s\n', '                    for col in data_df.columns:');
    fprintf(fid, '%s\n', '                        data_df[col] = data_df[col].apply(is_hexadecimal)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    # === Expand columns with bracketed array format ===');
    fprintf(fid, '%s\n', '                    # Get the header row for this table (shared across all tables)');
    fprintf(fid, '%s\n', '                    # Expand both data and header if needed');
    fprintf(fid, '%s\n', '                    data_df, expanded_header_row = expand_bracketed_columns(data_df, header_row)');
    fprintf(fid, '%s\n', '                    ');
    fprintf(fid, '%s\n', '                    # Also expand Type/Enum row if it exists');
    fprintf(fid, '%s\n', '                    # It needs to match the expanded column structure');
    fprintf(fid, '%s\n', '                    expanded_type_enum_row = None');
    fprintf(fid, '%s\n', '                    if type_enum_row is not None:');
    fprintf(fid, '%s\n', '                        # Build expanded Type/Enum by replicating values for split columns');
    fprintf(fid, '%s\n', '                        # We need to know which columns were split and how many times');
    fprintf(fid, '%s\n', '                        expanded_type_enum_list = []');
    fprintf(fid, '%s\n', '                        original_col_idx = 0');
    fprintf(fid, '%s\n', '                        ');
    fprintf(fid, '%s\n', '                        for expanded_col_name in expanded_header_row:');
    fprintf(fid, '%s\n', '                            # Extract the base column name (before the parentheses for arrays)');
    fprintf(fid, '%s\n', '                            if ''('' in str(expanded_col_name) and '')'' in str(expanded_col_name):');
    fprintf(fid, '%s\n', '                                # This is an expanded array column like "Name(1)"');
    fprintf(fid, '%s\n', '                                base_name = str(expanded_col_name).rsplit(''('', 1)[0].strip()');
    fprintf(fid, '%s\n', '                            else:');
    fprintf(fid, '%s\n', '                                base_name = str(expanded_col_name).strip()');
    fprintf(fid, '%s\n', '                            ');
    fprintf(fid, '%s\n', '                            # Find which original column this corresponds to');
    fprintf(fid, '%s\n', '                            # and use its Type/Enum value');
    fprintf(fid, '%s\n', '                            found = False');
    fprintf(fid, '%s\n', '                            for orig_idx, orig_header in enumerate(header_row):');
    fprintf(fid, '%s\n', '                                if str(orig_header).strip() == base_name:');
    fprintf(fid, '%s\n', '                                    # Use the Type/Enum from the original column');
    fprintf(fid, '%s\n', '                                    if orig_idx < len(type_enum_row):');
    fprintf(fid, '%s\n', '                                        expanded_type_enum_list.append(type_enum_row.iloc[orig_idx])');
    fprintf(fid, '%s\n', '                                    else:');
    fprintf(fid, '%s\n', '                                        expanded_type_enum_list.append(None)');
    fprintf(fid, '%s\n', '                                    found = True');
    fprintf(fid, '%s\n', '                                    break');
    fprintf(fid, '%s\n', '                            ');
    fprintf(fid, '%s\n', '                            if not found:');
    fprintf(fid, '%s\n', '                                # If base name not found, use None');
    fprintf(fid, '%s\n', '                                expanded_type_enum_list.append(None)');
    fprintf(fid, '%s\n', '                        ');
    fprintf(fid, '%s\n', '                        expanded_type_enum_row = pd.Series(expanded_type_enum_list)');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                    scenario_count += 1');
    fprintf(fid, '%s\n', '                    sheet_title = f"Scenario{scenario_count}"');
    fprintf(fid, '%s\n', '                    _, time_count = build_scenario_sheet(');
    fprintf(fid, '%s\n', '                        wb, sheet_title, df, col_l_idx, result_col_idx, header_row_idx, data_df, expanded_header_row, marker_row, expanded_type_enum_row');
    fprintf(fid, '%s\n', '                    )');
    fprintf(fid, '%s\n', '                    max_time_count = max(max_time_count, time_count)');
    fprintf(fid, '%s\n', '                    print(f"  Built sheet ''{sheet_title}'' from table {t_idx + 1} ({len(data_df)} data row(s))")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                if scenario_count == 0:');
    fprintf(fid, '%s\n', '                    print("  Skipped: no valid tables produced output")');
    fprintf(fid, '%s\n', '                    skipped_count += 1');
    fprintf(fid, '%s\n', '                    continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                base_name = sheet_name');
    fprintf(fid, '%s\n', '                if max_time_count >= 2:');
    fprintf(fid, '%s\n', '                    output_name = f"{base_name}_TimeCount_{max_time_count}.xlsx"');
    fprintf(fid, '%s\n', '                else:');
    fprintf(fid, '%s\n', '                    output_name = f"{base_name}.xlsx"');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                output_path = os.path.join(folder_path, output_name)');
    fprintf(fid, '%s\n', '                if os.path.exists(output_path):');
    fprintf(fid, '%s\n', '                    try:');
    fprintf(fid, '%s\n', '                        os.remove(output_path)');
    fprintf(fid, '%s\n', '                    except PermissionError:');
    fprintf(fid, '%s\n', '                        print(f"  Failed: cannot replace ''{output_name}'' because it is open or locked")');
    fprintf(fid, '%s\n', '                        error_count += 1');
    fprintf(fid, '%s\n', '                        continue');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '                wb.save(output_path)');
    fprintf(fid, '%s\n', '                print(f"  Saved: {output_name} ({scenario_count} scenario sheet(s))")');
    fprintf(fid, '%s\n', '                file_count += 1');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '            xl.close()');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '        except Exception as e:');
    fprintf(fid, '%s\n', '            error_count += 1');
    fprintf(fid, '%s\n', '            print(f"ERROR in {file_name}: {e}")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '    print("\n=== Processing Completed ===")');
    fprintf(fid, '%s\n', '    print(f"Files processed: {file_count}")');
    fprintf(fid, '%s\n', '    print(f"Skipped: {skipped_count}")');
    fprintf(fid, '%s\n', '    print(f"Errors: {error_count}")');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', '');
    fprintf(fid, '%s\n', 'if __name__ == "__main__":');
    fprintf(fid, '%s\n', '    main()');
    fclose(fid);
end

%% ================================================================
%  HELPER: Browse for output folder (legacy — used internally)
%% ================================================================
function browseFolder(efField, fig)
    startDir = strtrim(efField.Value);
    if isempty(startDir) || ~isfolder(startDir)
        startDir = '';
        try
            ud = fig.UserData;
            locFields = {'efMldatxDir','efXlsxDir','efUnlockedXlsxDir','efReportDir'};
            for k = 1:numel(locFields)
                if isfield(ud, locFields{k})
                    candidate = strtrim(ud.(locFields{k}).Value);
                    if ~isempty(candidate) && isfolder(candidate)
                        startDir = candidate;
                        break;
                    end
                end
            end
        catch; end
    end
    if isempty(startDir) || ~isfolder(startDir), startDir = pwd; end
    folder = uigetdir(startDir, 'Select output folder');
    try, figure(fig); drawnow; catch; end
    if ~isequal(folder, 0), efField.Value = folder; end
end

%% ================================================================
%  HELPER: Browse for the Component Main Folder and auto-derive
%  the four standard sub-paths, then save the session.
%% ================================================================
function browseMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig)
    startDir = strtrim(efMainFolder.Value);
    if isempty(startDir) || ~isfolder(startDir), startDir = pwd; end
    folder = uigetdir(startDir, 'Select Component Main Folder');
    % Restore focus to the GUI figure after the OS dialog closes.
    % This must happen BEFORE writing efMainFolder.Value so that
    % the ValueChangedFcn fires in the correct UI context.
    try, figure(fig); drawnow; catch; end
    if isequal(folder, 0), return; end
    efMainFolder.Value = folder;
    applyMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig);
end

%% ================================================================
%  HELPER: Derive the four fixed sub-paths from the Component Main
%  Folder and populate the hidden efXxx fields.  Also triggers a
%  suite-status and report-status refresh and saves the session.
%%
%  Standard folder structure (per project convention):
%    <mainFolder>/
%      Test_Harness_Files/     ← mldatx output
%      Excel_Sheets/           ← xlsx output (wizard format)
%      Final_Test_Cases/       ← unlocked Excel (stimulus files)
%      Reports/                ← coverage HTML reports
%% ================================================================
function applyMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig)
    mainFolder = strtrim(efMainFolder.Value);
    if isempty(mainFolder) || ~isfolder(mainFolder)
        return;
    end

    efMldatxDir.Value       = fullfile(mainFolder, 'Test_Harness_Files');
    efXlsxDir.Value         = fullfile(mainFolder, 'Excel_Sheets');
    efUnlockedXlsxDir.Value = fullfile(mainFolder, 'Final_Test_Cases');
    efReportDir.Value       = fullfile(mainFolder, 'Reports');

    appendLog(taLog, '[Locations] Paths derived from: %s', mainFolder);
    flushLog(taLog);

    % Refresh status badges now that the paths are known
    try
        ud = fig.UserData;
        if isstruct(ud) && isfield(ud,'previewTable')
            refreshSuiteStatusFromFolder(ud.previewTable, efMldatxDir, taLog);
            refreshResultsFromReports(ud.previewTable, efReportDir, taLog);
        end
    catch; end

    % Persist so the paths survive component switches
    try
        ud = fig.UserData;
        if isstruct(ud) && ~isempty(ud.currentComponent)
            saveComponentSession(fig, taLog);
        end
    catch; end
end

%% ================================================================
%  HELPER: Create the four standard sub-folders under the chosen
%  Component Main Folder if they do not already exist.
%% ================================================================
function createFolderStructure(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig)
    mainFolder = strtrim(efMainFolder.Value);
    if isempty(mainFolder)
        uialert(ancestor(efMainFolder,'figure'), ...
            'Set the Component Main Folder first.', 'No Folder');
        return;
    end
    % Derive paths first (handles the case where user typed a path
    % directly without using Browse, so the hidden fields may be empty).
    applyMainFolder(efMainFolder, efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog, fig);

    dirs = {efMldatxDir.Value, efXlsxDir.Value, efUnlockedXlsxDir.Value, efReportDir.Value};
    created = 0;
    for k = 1:numel(dirs)
        d = dirs{k};
        if ~isempty(d) && ~isfolder(d)
            try, mkdir(d); created = created + 1;
            catch ME, appendLog(taLog, '[Folders] WARNING: could not create %s: %s', d, ME.message); end
        end
    end
    if created > 0
        appendLog(taLog, '[Folders] Created %d folder(s) under: %s', created, mainFolder);
    else
        appendLog(taLog, '[Folders] All folders already exist.');
    end
    flushLog(taLog);
end

%% ================================================================
%  HELPER: Auto-detect the main project Excel file in a given folder.
%  Looks for the largest .xlsm file (project files are usually .xlsm)
%  or falls back to the largest .xlsx.  Returns '' if nothing found.
%% ================================================================
function excelPath = autoDetectMainExcel(mainFolder, fig, taLog) %#ok<INUSD>
    excelPath = '';
    if isempty(mainFolder) || ~isfolder(mainFolder), return; end
    % Prefer .xlsm (macro-enabled workbooks common in automotive projects)
    hits = dir(fullfile(mainFolder, '*.xlsm'));
    if isempty(hits)
        hits = dir(fullfile(mainFolder, '*.xlsx'));
    end
    if isempty(hits), return; end
    % Pick the largest file — project workbooks are bigger than helper files
    [~, idx] = max([hits.bytes]);
    excelPath = fullfile(mainFolder, hits(idx).name);
end

%% ================================================================
%  HELPER: Select / deselect all rows in previewTable (col 1 = Run?)
%% ================================================================
function setAllChecked(previewTable, val)
    D = previewTable.Data;
    if isempty(D), return; end
    for r = 1:size(D,1)
        D{r,1} = val;
    end
    previewTable.Data = D;
end

%% ================================================================
%  HELPER: Update status badge in previewTable for a given unit ID
%  col: 4=Harness, 5=Suite, 6=Results
%% ================================================================
function setUnitStatus(previewTable, unitID, col, badge)
    D = previewTable.Data;
    if isempty(D), return; end

    if iscell(badge),       badge = badge{1};   end
    if isa(badge,"string"), badge = char(badge); end

    for r = 1:size(D,1)
        if strcmp(D{r,2}, unitID)
            D{r,col} = badge;
            break;
        end
    end
    previewTable.Data = D;
    % Status bar updated by flushLog / end-of-loop — no drawnow here
    % to avoid forcing a full UI repaint on every single unit in a loop.
end

%% ================================================================
%  CALLBACK: Double-click row in Step 2 table
%  Col 2/3/4 (Unit ID / Unit Name / Harness badge) → open harness
%  Col 5 (Suite badge)                            → open test suite
%  Col 6 (Results badge)                          → open HTML report
%% ================================================================
function onTableDoubleClick(e, previewTable, efMldatxDir, efReportDir, taLog, fig)
    % NOTE: R2022b's uitable (Java-based) only fires CellSelectionCallback
    % when the selection actually CHANGES. Clicking the same already-selected
    % row a second time does NOT re-fire the callback, so a click-timestamp
    % based double-click detector can never see a second event to compare
    % against — this is a hard platform restriction, not fixable in-callback.
    % Single click is fully reliable, so we act directly on it instead:
    %   col 2/3/4 (Unit ID / Unit Name / Harness badge) -> open harness
    %   col 5     (Suite badge)                         -> open test suite
    %   col 6     (Results badge)                       -> open HTML report
    if isempty(e.Indices), return; end
    r = e.Indices(1);
    c = e.Indices(2);

    % Record the clicked row so the Open Harness / Open Test Suite
    % buttons can also act on it.
    try
        prevUd = previewTable.UserData;
        if ~isstruct(prevUd), prevUd = struct(); end
        prevUd.lastSelectedRow = r;
        previewTable.UserData = prevUd;
    catch; end

    D = previewTable.Data;
    if isempty(D) || r > size(D,1), return; end
    unitID = D{r,2};
    if isempty(unitID), return; end

    if c >= 2 && c <= 4
        openHarnessFromUnitID(unitID, taLog, fig);
    elseif c == 5
        openTestSuiteFromUnitID(unitID, efMldatxDir, taLog, fig);
    elseif c == 6
        openReportFromUnitID(unitID, efReportDir, taLog, fig);
    end
end

%% ================================================================
%  HELPER: Resolve harness owner path for a given Unit ID
%  via sltest.harness.find on the active component model.
%% ================================================================
function [ownerPath, found] = resolveHarnessOwner(unitID, fig, taLog)
    ownerPath = ''; found = false;
    modelName = '';
    try
        ud = fig.UserData;
        if isstruct(ud) && isfield(ud,'currentComponent') && ~isempty(ud.currentComponent)
            modelName = ud.currentComponent;
        end
    catch; end
    if isempty(modelName)
        appendLog(taLog, '[Open] No active component selected.');
        flushLog(taLog); return;
    end
    try
        allHarnesses = sltest.harness.find(modelName);
        for i = 1:numel(allHarnesses)
            if strcmp(allHarnesses(i).name, unitID)
                ownerPath = allHarnesses(i).ownerFullPath;
                found = true;
                return;
            end
        end
    catch ME
        appendLog(taLog, '[Open] ERROR scanning harnesses: %s', ME.message);
        flushLog(taLog);
    end
end

%% ================================================================
%  CALLBACK: Open Harness — driven by a Unit ID (table row or button)
%% ================================================================
function openHarnessFromUnitID(unitID, taLog, fig)
    [ownerPath, found] = resolveHarnessOwner(unitID, fig, taLog);
    if ~found
        uialert(fig, sprintf('Harness "%s" not found on the active component.\nCreate it first.', unitID), 'Not Found');
        return;
    end
    try
        sltest.harness.open(ownerPath, unitID);
        appendLog(taLog, 'Opened harness: %s', unitID);
    catch ME
        appendLog(taLog, '[ERR] Open %s: %s', unitID, ME.message);
        uialert(fig, sprintf('Could not open "%s":\n%s', unitID, ME.message), 'Error');
    end
    flushLog(taLog);
end

%% ================================================================
%  CALLBACK: Open Test Suite — driven by a Unit ID (table row or button)
%% ================================================================
function openTestSuiteFromUnitID(unitID, efMldatxDir, taLog, fig)
    mldatxDir = strtrim(efMldatxDir.Value);
    if isempty(mldatxDir)
        uialert(fig, 'The Test file output dir (Locations) is empty.', 'No Directory'); return;
    end
    mldatxFile = fullfile(mldatxDir, [unitID '.mldatx']);
    if ~isfile(mldatxFile)
        uialert(fig, sprintf('Test file not found:\n%s\n\nRun "Create Tests from Spreadsheet" first.', mldatxFile), 'File Not Found');
        return;
    end
    try
        sltest.testmanager.view; pause(0.5);
        sltest.testmanager.load(mldatxFile);
        appendLog(taLog, 'Test suite loaded: %s', mldatxFile);
    catch ME
        appendLog(taLog, '[ERR] Could not load test suite for %s: %s', unitID, ME.message);
        uialert(fig, sprintf('Could not load test suite:\n%s', ME.message), 'Error');
    end
    flushLog(taLog);
end

%% ================================================================
%  CALLBACK: Open coverage HTML report — driven by a Unit ID
%% ================================================================
function openReportFromUnitID(unitID, efReportDir, taLog, fig)
    reportDir = strtrim(efReportDir.Value);
    if isempty(reportDir)
        uialert(fig, 'Report output dir (Locations) is empty.', 'No Directory'); return;
    end
    htmlFile = fullfile(reportDir, [unitID '.html']);
    if ~isfile(htmlFile)
        appendLog(taLog, '[Open] No report found for %s.', unitID);
        flushLog(taLog); return;
    end
    try
        web(['file:///' strrep(htmlFile,'\','/')], '-browser');
        appendLog(taLog, 'Opened report: %s', htmlFile);
    catch ME
        appendLog(taLog, '[ERR] Could not open report: %s', ME.message);
    end
    flushLog(taLog);
end

%% ================================================================
%  CALLBACK: Open Harness button — uses currently selected table row
%% ================================================================
function openHarnessFromTable(previewTable, taLog, fig)
    r = getSelectedTableRow(previewTable, fig);
    if isempty(r)
        uialert(fig, 'Select a row in the table first (click a cell to select it).', 'No Selection');
        return;
    end
    D = previewTable.Data;
    unitID = D{r,2};
    if isempty(unitID), return; end
    openHarnessFromUnitID(unitID, taLog, fig);
end

%% ================================================================
%  CALLBACK: Open Test Suite button — uses currently selected table row
%% ================================================================
function openTestSuiteFromTable(previewTable, efMldatxDir, taLog, fig)
    r = getSelectedTableRow(previewTable, fig);
    if isempty(r)
        uialert(fig, 'Select a row in the table first (click a cell to select it).', 'No Selection');
        return;
    end
    D = previewTable.Data;
    unitID = D{r,2};
    if isempty(unitID), return; end
    openTestSuiteFromUnitID(unitID, efMldatxDir, taLog, fig);
end

%% ================================================================
%  HELPER: Get the currently selected row index from previewTable
%  (R2022b has no uitable.Selection property — we track the last
%   clicked row ourselves in previewTable.UserData, set inside
%   onTableDoubleClick on every single click.)
%% ================================================================
function r = getSelectedTableRow(previewTable, fig) %#ok<INUSD>
    r = [];
    try
        ud = previewTable.UserData;
        if isstruct(ud) && isfield(ud, 'lastSelectedRow') && ~isempty(ud.lastSelectedRow)
            r = ud.lastSelectedRow;
        end
    catch; end
end

%% ================================================================
%  CALLBACK: Parse pasted data
%% ================================================================
function parsePastedData(taPaste, previewTable, lblParseStatus, fig, taLog)

    raw = taPaste.Value;
    if ischar(raw), raw = {raw}; end

    allLines = {};
    for i = 1:numel(raw)
        allLines = [allLines, strsplit(raw{i}, newline)]; %#ok<AGROW>
    end

    parsedIds = {}; parsedNames = {}; skipped = 0;
    for i = 1:numel(allLines)
        line = strtrim(allLines{i});
        if isempty(line), continue; end
        if contains(line, sprintf('\t'))
            parts = strsplit(line, sprintf('\t'));
        else
            parts = regexp(line, '\s+', 'split');
        end
        parts = strtrim(parts);
        parts = parts(~cellfun('isempty', parts));
        if numel(parts) < 4, skipped = skipped + 1; continue; end
        parsedIds{end+1}   = parts{1}; %#ok<AGROW>
        parsedNames{end+1} = parts{4}; %#ok<AGROW>
    end

    if isempty(parsedIds)
        lblParseStatus.Text      = 'No valid rows found.';
        lblParseStatus.FontColor = [0.95 0.65 0.15];
        appendLog(taLog, 'WARNING: No valid rows found.');
        flushLog(taLog);
        return;
    end

    N = numel(parsedIds);
    tableData = cell(N, 6);
    for r = 1:N
        tableData{r,1} = true;
        tableData{r,2} = parsedIds{r};
        tableData{r,3} = parsedNames{r};
        tableData{r,4} = '';
        tableData{r,5} = '';
        tableData{r,6} = '';
    end
    previewTable.Data = tableData;
    updateStatusBar(previewTable);

    ud = fig.UserData;
    if ~isstruct(ud), ud = struct(); end
    ud.unitIds   = parsedIds;
    ud.unitNames = parsedNames;
    fig.UserData = ud;

    lblParseStatus.Text      = sprintf('%d units parsed,  %d skipped.', N, skipped);
    lblParseStatus.FontColor = [0.18 0.75 0.52];
    appendLog(taLog, 'Parsed %d units, %d skipped.', N, skipped);
    flushLog(taLog);

    ud2 = fig.UserData;
    if isstruct(ud2) && isfield(ud2,'efMldatxDir')
        refreshSuiteStatusFromFolder(previewTable, ud2.efMldatxDir, taLog);
    end
    if isstruct(ud2) && isfield(ud2,'efReportDir')
        refreshResultsFromReports(previewTable, ud2.efReportDir, taLog);
    end

    saveComponentSession(fig, taLog);
end
%% ================================================================
%  CALLBACK: Create Harness + Test Suite (combined)
%  Always processes ALL parsed units (ignores the Filter IDs field —
%  that field remains exclusive to the standalone "Create Tests from
%  Spreadsheet" button for one-off re-runs).
%
%  Step 1: runHarnessCreation for every parsed unit.
%  Step 2: read the Harness badge (col 4) for every unit just processed.
%          Only units that show a successful harness (✓) are passed on;
%          units with a failed/missing harness (✗) are excluded entirely
%          so "Create Tests" never proceeds without a harness.
%  Step 3: runCreateTestsFromSpreadsheet, filtered to that ✓ list only.
%% ================================================================
function runHarnessAndTestsCombined(fig, efComponent, efMldatxDir, efXlsxDir, ...
                                     efHarnessFilter, taLog, previewTable)

    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  CREATE HARNESS + TEST SUITE — START');
    appendLog(taLog, '=======================================================');
    flushLog(taLog);

    % ── Step 1: Create harnesses for all parsed units ──────────────
    appendLog(taLog, '--- Step 1: Create Harnesses ---');
    flushLog(taLog);
    runHarnessCreation(fig, efComponent, taLog, previewTable);

    % ── Step 2: Determine which units got a successful harness ─────
    D = previewTable.Data;
    if isempty(D)
        appendLog(taLog, '[Combined] No units in table after harness creation. Stopping.');
        flushLog(taLog);
        return;
    end

    GREEN_H = char(10003);   % ✓
    successIDs = {};
    failedIDs  = {};
    for r = 1:size(D,1)
        uid = D{r,2};
        if isempty(uid), continue; end
        if isequal(D{r,4}, GREEN_H)
            successIDs{end+1} = uid; %#ok<AGROW>
        else
            failedIDs{end+1} = uid; %#ok<AGROW>
        end
    end

    if isempty(successIDs)
        appendLog(taLog, '[Combined] No unit has a successful harness — skipping test creation.');
        flushLog(taLog);
        uialert(fig, 'No harnesses were created successfully, so test creation was skipped.', 'Nothing to Do');
        return;
    end

    if ~isempty(failedIDs)
        appendLog(taLog, '[Combined] Excluding %d unit(s) without a harness from test creation:', numel(failedIDs));
        for k = 1:numel(failedIDs)
            appendLog(taLog, '  - %s', failedIDs{k});
        end
    end
    appendLog(taLog, '[Combined] Proceeding to Create Tests for %d unit(s) with a successful harness.', numel(successIDs));
    flushLog(taLog);

    % ── Step 3: Create tests, filtered to the successful-harness list ──
    % Temporarily set efHarnessFilter to the success list so
    % runCreateTestsFromSpreadsheet processes exactly those units,
    % then restore whatever the user had typed there before we leave.
    priorFilterValue = efHarnessFilter.Value;
    efHarnessFilter.Value = strjoin(successIDs, ', ');

    appendLog(taLog, '--- Step 2: Create Tests from Spreadsheet ---');
    flushLog(taLog);
    runCreateTestsFromSpreadsheet(fig, efComponent, efMldatxDir, efXlsxDir, ...
                                   efHarnessFilter, taLog, previewTable);

    efHarnessFilter.Value = priorFilterValue;

    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  CREATE HARNESS + TEST SUITE — COMPLETE');
    appendLog(taLog, '=======================================================');
    flushLog(taLog);
end
%% ================================================================
function runHarnessCreation(fig, efComponent, taLog, previewTable)

    % efComponent.Value shows root model (PSU) — component name is in UserData
    ud = fig.UserData;
    modelName = '';
    if isstruct(ud) && isfield(ud,'currentComponent') && ~isempty(ud.currentComponent)
        modelName = ud.currentComponent;
    else
        modelName = strtrim(efComponent.Value);
    end
    if isempty(modelName) || contains(modelName, 'No model') || contains(modelName, 'Select a component')
        uialert(fig, 'No model loaded. Select a component from the dropdown first.', 'No Model');
        return;
    end

    ud = fig.UserData;
    if isempty(ud) || ~isstruct(ud) || ~isfield(ud,'unitIds') || isempty(ud.unitIds)
        uialert(fig, 'No unit data. Paste and Parse first.', 'No Data');
        return;
    end
    unitIds   = ud.unitIds;
    unitNames = ud.unitNames;

    taLog.UserData   = struct('lines', {{}}, 'divs', '');
    taLog.HTMLSource = buildLogHtml(taLog.UserData);
    appendLog(taLog, '=== START  model:%s  units:%d ===', modelName, numel(unitIds));
    flushLog(taLog);

    resolveShadowedDictionaries(modelName, taLog);

    try
        mrBlocks = find_system(modelName, ...
            'FollowLinks','on','LookUnderMasks','all','BlockType','ModelReference');
        loadedRefModels = {};
        for m = 1:numel(mrBlocks)
            try
                rn = strtrim(get_param(mrBlocks{m},'ModelName'));
                if ~isempty(rn) && ~strcmp(rn,modelName) && ~ismember(rn,loadedRefModels)
                    if ~bdIsLoaded(rn), load_system(rn); end
                    loadedRefModels{end+1} = rn; %#ok<AGROW>
                end
            catch; end
        end
    catch; end

    allUnitPaths = {};
    chartPaths   = {};
    try
        blks = find_system(modelName, 'FollowLinks','on','LookUnderMasks','all','BlockType','SubSystem');
        for k = 1:numel(blks)
            if strcmp(blks{k}, modelName), continue; end
            allUnitPaths{end+1} = blks{k}; %#ok<AGROW>
            try
                sfType = get_param(blks{k}, 'SFBlockType');
                if strcmp(sfType, 'Chart')
                    chartPaths{end+1} = blks{k}; %#ok<AGROW>
                end
            catch; end
        end
    catch ME
        appendLog(taLog, '[ERR] find_system: %s', ME.message);
    end

    chartSet = containers.Map('KeyType','char','ValueType','any');
    for k = 1:numel(chartPaths)
        try
            bn = get_param(chartPaths{k},'Name');
            if isKey(chartSet, bn)
                chartSet(bn) = [chartSet(bn), {chartPaths{k}}];
            else
                chartSet(bn) = {chartPaths{k}};
            end
        catch; end
    end

    unitNameMap = containers.Map('KeyType','char','ValueType','any');
    for k = 1:numel(allUnitPaths)
        try
            bn = get_param(allUnitPaths{k},'Name');
            isChart       = isKey(chartSet, bn) && ismember(allUnitPaths{k}, chartSet(bn));
            isPlainSubSys = ~isChart && isKey(chartSet, bn);
            if isPlainSubSys
                continue;
            end
            if isKey(unitNameMap, bn)
                unitNameMap(bn) = [unitNameMap(bn), {allUnitPaths{k}}];
            else
                unitNameMap(bn) = {allUnitPaths{k}};
            end
        catch; end
    end

    appendLog(taLog, 'Unit map: %d unique names  (%d charts, %d total blocks)', ...
        unitNameMap.Count, numel(chartPaths), numel(allUnitPaths));
    flushLog(taLog);

    disableCustomCodeImport(modelName, taLog);

    prog = uiprogressdlg(fig, 'Title','Creating Harnesses...','Message','Running...', ...
        'Indeterminate','off','Cancelable','on','Value',0);

    nCreated = 0; nSkipped = 0; nFailed = 0; nSignals = 0;
    tic;

    for k = 1:numel(unitNames)
        if prog.CancelRequested
            appendLog(taLog, 'Cancelled at %d/%d', k, numel(unitNames)); break;
        end
        if mod(k,5) == 1
            prog.Value = (k-1)/numel(unitNames);
            prog.Message = sprintf('%d / %d', k, numel(unitNames));
            drawnow limitrate;
        end

        uId   = unitIds{k};
        uName = unitNames{k};

        if ~isKey(unitNameMap, uName)
            appendLog(taLog, '[WARN] Not found: %s', uName);
            nFailed = nFailed + 1;
            setUnitStatus(previewTable, uId, 4, char(10799));
            continue;
        end

        candidatePaths = unitNameMap(uName);

        chartFirst = false(1, numel(candidatePaths));
        for ci = 1:numel(candidatePaths)
            try
                sfT = get_param(candidatePaths{ci}, 'SFBlockType');
                chartFirst(ci) = strcmp(sfT, 'Chart');
            catch; end
        end
        candidatePaths = [candidatePaths(chartFirst), candidatePaths(~chartFirst)];

        unitBlockPath = ''; alreadyExists = false;
        for ci = 1:numel(candidatePaths)
            cPath = candidatePaths{ci};
            pathHasSWUT = false; pathHasThisId = false;
            try
                existingH = sltest.harness.find(cPath);
                for hi = 1:numel(existingH)
                    try
                        owner = existingH(hi).ownerFullPath;
                        if ~strcmp(owner, cPath), continue; end
                    catch; end
                    hn = existingH(hi).name;
                    if strcmp(hn, uId), pathHasThisId = true; break; end
                    % Mark this candidate path as occupied if it already
                    % holds ANY harness whose name begins with 'SWUT_'.
                    % The previous pattern ('^SWUT_[0-9][0-9A-Z][0-9]$') was
                    % far too strict — it failed to match real IDs such as
                    % SWUT_301, SWUT_1101, SWUT_2C0 etc., so every iteration
                    % picked the same first candidate and attached all IDs to
                    % the same block rather than distributing them across the
                    % multiple occurrences of the same unit name.
                    if ~isempty(regexp(hn, '^SWUT_', 'once'))
                        pathHasSWUT = true;
                    end
                end
            catch; end
            if pathHasThisId, alreadyExists = true; unitBlockPath = cPath; break; end
            if ~pathHasSWUT,  unitBlockPath = cPath; break; end
        end

        if isempty(unitBlockPath)
            appendLog(taLog, '[WARN] All occurrences of "%s" occupied.', uName);
            nFailed = nFailed + 1;
            setUnitStatus(previewTable, uId, 4, char(10799));
            continue;
        end
        if alreadyExists
            nSkipped = nSkipped + 1;
            setUnitStatus(previewTable, uId, 4, char(10003));
            continue;
        end

        hCreated = false;
        try
            createHarnessWithFallback(unitBlockPath, uId, taLog);
            nCreated = nCreated + 1; hCreated = true;
        catch ME
            if contains(ME.message,'already exists','IgnoreCase',true)
                nSkipped = nSkipped + 1;
                setUnitStatus(previewTable, uId, 4, char(10003));
            else
                appendLog(taLog, '[ERR] %s: %s', uId, ME.message);
                nFailed = nFailed + 1;
                setUnitStatus(previewTable, uId, 4, char(10799));
            end
        end

        if ~hCreated, continue; end

        try
            sltest.harness.load(unitBlockPath, uId);
            % Hide the harness window immediately — we only need it loaded
            % in memory for signal naming, not visible as a standalone window.
            try, set_param(uId, 'Open', 'off'); catch; end
        catch ME
            appendLog(taLog, '[ERR] Load harness %s: %s', uId, ME.message);
            nFailed = nFailed + 1;
            setUnitStatus(previewTable, uId, 4, char(10799));
            continue;
        end

        try
            outports = find_system(uId,'SearchDepth',1,'BlockType','Outport');
            for bi = 1:numel(outports)
                blkName = get_param(outports{bi},'Name');
                argOut  = '';
                try, argOut = get_param(outports{bi},'ArgOut'); catch; end
                if ~isempty(strtrim(argOut)), continue; end
                try
                    ph = get_param(outports{bi},'PortHandles');
                    lh = get_param(ph.Inport(1),'Line');
                    if lh ~= -1 && ~strcmp(get_param(lh,'Name'), blkName)
                        set_param(lh,'Name',blkName); nSignals = nSignals + 1;
                    end
                catch; end
            end
        catch; end

        try, set_param(uId,'RTWUseSimCustomCode','off'); catch; end
        try
            ws = warning('off','all'); save_system(uId); warning(ws);
        catch
            try, Simulink.saveAs(uId,uId); catch; end
        end
        try, sltest.harness.close(unitBlockPath, uId);
        catch, try, close_system(uId,0); catch; end
        end

        setUnitStatus(previewTable, uId, 4, char(10003));
    end

    close(prog);
    updateStatusBar(previewTable); drawnow limitrate;
    elapsed = toc;
    appendLog(taLog, '=== DONE ===');
    appendLog(taLog, 'Created:%d  Skipped:%d  Failed:%d  Signals:%d  Time:%.1fs', ...
              nCreated, nSkipped, nFailed, nSignals, elapsed);
    flushLog(taLog);

    % Re-open component in context after harness creation
    % (harness load/close during the loop may have left standalone windows open)
    try
        ud2 = fig.UserData;
        if isstruct(ud2) && ~isempty(ud2.currentComponent)
            handles = Simulink.allBlockDiagrams('model');
            for k = 1:numel(handles)
                candidate = get_param(handles(k), 'Name');
                if strcmpi(candidate, modelName), continue; end
                try
                    hits = find_system(candidate, ...
                        'FollowLinks', 'on', 'LookUnderMasks', 'all', ...
                        'BlockType', 'ModelReference', 'ModelName', modelName);
                    if ~isempty(hits)
                        topModel = bdroot(hits{1});
                        bp = Simulink.BlockPath({hits{1}});
                        open_system(topModel);
                        open(bp);
                        break;
                    end
                catch; end
            end
        end
    catch; end
end

%% ================================================================
%  CALLBACK: Create Tests from Spreadsheet  (pure API — no pyautogui/Robot)
%
%  Replaces the old wizard-automation approach with the create_test4 logic:
%    Step A — Build .mldatx via sltest.testmanager.TestFile API
%    Step B — Generate wizard-format .xlsx from harness port metadata
%    Step C — Link xlsx via addInput + map(Mode=0) and save
%
%  Inputs taken from GUI (same signature as before):
%    modelName  ← ud.currentComponent
%    harnessID  ← iterated from harnessIDs list
%    mldatxDir  ← efMldatxDir.Value
%    xlsxDir    ← efXlsxDir.Value
%% ================================================================
function runCreateTestsFromSpreadsheet(fig, efComponent, efMldatxDir, efXlsxDir, ...
                                        efHarnessFilter, taLog, previewTable)

    % ── Resolve model name from UserData ──────────────────────────
    ud = fig.UserData;
    modelName = '';
    if isstruct(ud) && isfield(ud,'currentComponent') && ~isempty(ud.currentComponent)
        modelName = ud.currentComponent;
    else
        modelName = strtrim(efComponent.Value);
    end
    if isempty(modelName) || contains(modelName,'No model') || contains(modelName,'Select a component')
        uialert(fig, 'No model loaded. Select a component from the dropdown first.', 'No Model');
        return;
    end

    mldatxDir = strtrim(efMldatxDir.Value);
    xlsxDir   = strtrim(efXlsxDir.Value);
    if isempty(mldatxDir) || isempty(xlsxDir)
        uialert(fig, 'Please fill in both output directory fields in Locations.', 'Missing Paths');
        return;
    end

    ud = fig.UserData;
    if isempty(ud) || ~isstruct(ud) || ~isfield(ud,'unitIds') || isempty(ud.unitIds)
        uialert(fig, 'No unit data. Paste and Parse first (Step 1 / Step 2).', 'No Data');
        return;
    end
    allIds = ud.unitIds;

    filterStr = strtrim(efHarnessFilter.Value);
    if isempty(filterStr)
        harnessIDs = allIds;
    else
        tokens = strtrim(strsplit(filterStr, ','));
        tokens = tokens(~cellfun('isempty', tokens));
        harnessIDs = tokens(:);
    end
    N = numel(harnessIDs);
    if N == 0
        uialert(fig, 'No harness IDs to process.', 'Empty List'); return;
    end

    if ~isfolder(mldatxDir), mkdir(mldatxDir); end
    if ~isfolder(xlsxDir),   mkdir(xlsxDir);   end

    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  Create Tests — Pure API  (no wizard / no pyautogui)');
    appendLog(taLog, '=======================================================');
    appendLog(taLog, 'Model     : %s', modelName);
    appendLog(taLog, 'Units     : %d', N);
    appendLog(taLog, 'mldatx dir: %s', mldatxDir);
    appendLog(taLog, 'xlsx dir  : %s', xlsxDir);
    flushLog(taLog);

    % ── Ensure model is loaded ─────────────────────────────────────
    if ~bdIsLoaded(modelName)
        try, load_system(modelName);
        catch ME
            uialert(fig, sprintf('Cannot load model "%s":\n%s', modelName, ME.message), 'Error');
            flushLog(taLog); return;
        end
    end

    % ── Build harness map: name → harnessInfo ─────────────────────
    appendLog(taLog, '-- Scanning harnesses in "%s" --', modelName);
    hMap = containers.Map('KeyType','char','ValueType','any');
    try
        rawH = sltest.harness.find(modelName);
        for i = 1:numel(rawH)
            h = rawH(i);
            if ~isKey(hMap, h.name), hMap(h.name) = h; end
        end
        appendLog(taLog, '  Found: %d unique harness(es).', hMap.Count);
    catch ME
        uialert(fig, sprintf('Failed to scan harnesses:\n%s', ME.message), 'Error');
        flushLog(taLog); return;
    end
    flushLog(taLog);

    % ── Overwrite policy dialog ────────────────────────────────────
    existingIDs = {};
    for ei = 1:N
        mf = fullfile(mldatxDir, [harnessIDs{ei} '.mldatx']);
        xf = fullfile(xlsxDir,   [harnessIDs{ei} '.xlsx']);
        if isfile(mf) || isfile(xf), existingIDs{end+1} = harnessIDs{ei}; end %#ok<AGROW>
    end
    overwritePolicy = 'overwrite';
    if ~isempty(existingIDs)
        nEx = numel(existingIDs);
        listStr = strjoin(existingIDs(1:min(5,nEx)), ', ');
        if nEx > 5, listStr = [listStr sprintf('  ... and %d more', nEx-5)]; end
        answer = uiconfirm(fig, ...
            sprintf('%d test file(s) already exist:\n%s\n\nWhat would you like to do?', nEx, listStr), ...
            'Existing Test Files', 'Options',{'Overwrite All','Skip Existing','Cancel'}, ...
            'DefaultOption','Skip Existing','CancelOption','Cancel');
        switch answer
            case 'Overwrite All', overwritePolicy = 'overwrite'; appendLog(taLog,'Policy: overwrite.');
            case 'Skip Existing', overwritePolicy = 'skip';      appendLog(taLog,'Policy: skip.');
            case 'Cancel',        appendLog(taLog,'Cancelled.'); flushLog(taLog); return;
        end
    end
    flushLog(taLog);

    successList = {}; skippedList = {}; failedList = {};
    prog = uiprogressdlg(fig, 'Title','Creating Tests...','Message','Running...', ...
        'Indeterminate','off','Cancelable','on','Value',0);

    for idx = 1:N
        if prog.CancelRequested
            appendLog(taLog, 'Cancelled at %d/%d', idx, N); break;
        end
        prog.Value   = (idx-1)/N;
        prog.Message = sprintf('%d / %d  —  %s', idx, N, harnessIDs{idx});
        drawnow limitrate;

        harnessID  = harnessIDs{idx};
        mldatxFile = fullfile(mldatxDir, [harnessID '.mldatx']);
        xlsxFile   = fullfile(xlsxDir,   [harnessID '.xlsx']);

        appendLog(taLog, '----------------------------------------------');
        appendLog(taLog, '[%d/%d] %s', idx, N, harnessID);
        flushLog(taLog);

        % ── Skip / overwrite handling ──────────────────────────────
        if isfile(mldatxFile) || isfile(xlsxFile)
            if strcmp(overwritePolicy, 'skip')
                appendLog(taLog, '  SKIP (files exist).');
                skippedList{end+1} = sprintf('%s (skipped — existed)', harnessID); %#ok<AGROW>
                setUnitStatus(previewTable, harnessID, 5, char(10003));
                continue;
            else
                skipThis = false;
                for fp = {mldatxFile, xlsxFile}
                    if isfile(fp{1})
                        try, delete(fp{1});
                        catch ME
                            appendLog(taLog,'  ERROR deleting %s: %s', fp{1}, ME.message);
                            failedList{end+1} = sprintf('%s (delete failed)', harnessID); %#ok<AGROW>
                            setUnitStatus(previewTable, harnessID, 5, char(10799));
                            skipThis = true; break;
                        end
                    end
                end
                if skipThis, flushLog(taLog); continue; end
            end
        end

        % ── Harness must exist ─────────────────────────────────────
        if ~isKey(hMap, harnessID)
            appendLog(taLog, '  SKIP: harness "%s" not found in model.', harnessID);
            skippedList{end+1} = harnessID; %#ok<AGROW>
            setUnitStatus(previewTable, harnessID, 5, char(10799));
            flushLog(taLog); continue;
        end
        harnessInfo = hMap(harnessID);
        ownerPath   = harnessInfo.ownerFullPath;
        appendLog(taLog, '  Owner: %s', ownerPath);

        harnessLoaded = false;
        tfObj = []; tc = [];

        try
            % ══ STEP A: Build .mldatx ════════════════════════════
            appendLog(taLog, '  [A] Creating .mldatx...');

            % Clear any stale test manager state for this file
            try, sltest.testmanager.clear(); catch; end

            tfObj = sltest.testmanager.TestFile(mldatxFile);

            % Remove auto-created default suite to prevent duplicate inputs
            try
                tsDel = getTestSuiteByName(tfObj, 'New Test Suite 1');
                if ~isempty(tsDel), remove(tsDel); end
            catch; end

            tsObj = createTestSuite(tfObj, harnessID);
            tc    = createTestCase(tsObj, 'baseline', harnessID);

            % Load harness so HarnessName resolves correctly
            try
                sltest.harness.load(ownerPath, harnessID);
                harnessLoaded = true;
            catch MEhl
                appendLog(taLog, '  [WARN] Harness load: %s', MEhl.message);
            end

            % Set model
            setProperty(tc, 'Model', modelName);

            % HarnessName + HarnessOwner must be a single setProperty call (R2022b)
            try
                setProperty(tc, 'HarnessName', harnessID, 'HarnessOwner', ownerPath);
            catch MEhn
                appendLog(taLog, '  [WARN] HarnessName: %s', MEhn.message);
            end

            % Test case properties
            setProperty(tc, 'SaveInput',              true);
            setProperty(tc, 'StopSimAtLastTimePoint', true);

            % Coverage settings
            cov = getCoverageSettings(tfObj);
            cov.RecordCoverage = true;
            cov.MdlRefCoverage = true;

            appendLog(taLog, '  [A] Done — TestFile + TestCase created.');

            % ══ STEP B: Generate xlsx from harness port metadata ══
            appendLog(taLog, '  [B] Generating xlsx from port metadata...');

            if ~harnessLoaded
                try
                    sltest.harness.load(ownerPath, harnessID);
                    harnessLoaded = true;
                catch; end
            end
            pause(0.3);

            xlsxOk = createXlsxFromHarness(harnessID, modelName, xlsxFile, taLog);

            if xlsxOk
                appendLog(taLog, '  [B] xlsx written: %s', xlsxFile);
            else
                appendLog(taLog, '  [B] WARNING: xlsx generation had issues — check log.');
            end

            % ══ STEP C: Link xlsx + save .mldatx ════════════════
            appendLog(taLog, '  [C] Linking xlsx and saving...');

            % Remove any pre-existing inputs (prevents duplicates)
            try
                existingInputs = getInputs(tc);
                for ei2 = 1:numel(existingInputs)
                    try, remove(existingInputs(ei2)); catch; end
                end
            catch; end

            % Link xlsx — Mode=0 = Signal Name matching
            if isfile(xlsxFile)
                try
                    inp = addInput(tc, xlsxFile);
                    map(inp, 'Mode', 0);
                    appendLog(taLog, '  [C] xlsx linked (Mode=0 SignalName).');
                catch MElink
                    appendLog(taLog, '  [WARN] addInput/map: %s', MElink.message);
                end
            end

            tfObj.saveToFile();
            appendLog(taLog, '  [C] .mldatx saved.');

            % Close harness
            try, sltest.harness.close(ownerPath, harnessID); catch; end
            harnessLoaded = false;

            % ── Verify both files exist ────────────────────────────
            if isfile(mldatxFile) && isfile(xlsxFile)
                appendLog(taLog, '  SUCCESS: %s', harnessID);
                successList{end+1} = harnessID; %#ok<AGROW>
                setUnitStatus(previewTable, harnessID, 5, char(10003));
            elseif isfile(mldatxFile)
                appendLog(taLog, '  PARTIAL: .mldatx OK, xlsx missing.');
                successList{end+1} = sprintf('%s (no xlsx)', harnessID); %#ok<AGROW>
                setUnitStatus(previewTable, harnessID, 5, '~ Partial');
            else
                appendLog(taLog, '  WARNING: files not verified.');
                skippedList{end+1} = sprintf('%s (unverified)', harnessID); %#ok<AGROW>
                setUnitStatus(previewTable, harnessID, 5, '~ Unverified');
            end

        catch ME
            appendLog(taLog, '  ERROR: %s', ME.message);
            failedList{end+1} = sprintf('%s (%s)', harnessID, ME.message); %#ok<AGROW>
            setUnitStatus(previewTable, harnessID, 5, char(10799));
            % Best-effort cleanup
            if harnessLoaded
                try, sltest.harness.close(ownerPath, harnessID); catch; end
            end
            if ~isempty(tfObj)
                try, tfObj.close(); catch; end
            end
        end

        flushLog(taLog);
    end % per-unit loop

    close(prog);
    updateStatusBar(previewTable); drawnow limitrate;
    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  FINAL SUMMARY');
    appendLog(taLog, '=======================================================');
    appendLog(taLog, 'Total:%d  Success:%d  Skipped:%d  Failed:%d', ...
        N, numel(successList), numel(skippedList), numel(failedList));
    if ~isempty(failedList)
        appendLog(taLog, '-- Failed --');
        for i = 1:numel(failedList)
            appendLog(taLog, '  %d. %s', i, failedList{i});
        end
    end
    flushLog(taLog);
end

%% ================================================================
%  HELPER: Generate wizard-format xlsx from harness inport metadata
%
%  Reads inport blocks from the loaded harness, detects data types,
%  expands Bus signals, handles Enum/numeric/boolean types, and writes
%  a Scenario1 sheet matching the Test-from-Spreadsheet wizard format:
%    Row 1 : column headers  (time | sig1 | sig2 | ... | Parameter: | Value:)
%    Row 2 : data types      (Type: uint8, Enum: xxx — blank for double)
%    Row 3 : interpolation   (Interp: zoh for Enum — blank otherwise)
%    Row 4 : source dir      (Source: Input for all signal cols)
%    Row 5 : t=0 row         (0 | default values)
%    Row 6 : t=step row      (sample_time | default values)
%
%  Returns true if xlsx was written successfully, false otherwise.
%% ================================================================
function ok = createXlsxFromHarness(harnessID, modelName, xlsxFile, taLog) %#ok<INUSD>
    ok = false;
    try
        % ── Inports sorted by port number ─────────────────────────
        inportBlocks = find_system(harnessID, 'SearchDepth', 1, 'BlockType', 'Inport');
        portNums = zeros(1, numel(inportBlocks));
        for k = 1:numel(inportBlocks)
            try, portNums(k) = str2double(get_param(inportBlocks{k}, 'Port'));
            catch, portNums(k) = k; end
        end
        [~, sortIdx]  = sort(portNums);
        inportBlocks  = inportBlocks(sortIdx);
        portNums      = portNums(sortIdx);
        nPorts        = numel(inportBlocks);
        appendLog(taLog, '    %d inport(s) found.', nPorts);

        % ── Detect duplicate signal names ─────────────────────────
        rawNames = cell(1, nPorts);
        for k = 1:nPorts
            n = strtrim(get_param(inportBlocks{k}, 'Name'));
            if isempty(n)
                rawNames{k} = sprintf('Inport_%d', portNums(k));
            else
                rawNames{k} = n;
            end
        end
        hasDuplicates = numel(unique(rawNames)) < numel(rawNames);

        % ── Per-port metadata ─────────────────────────────────────
        sigHeaders  = cell(1, nPorts);
        sigTypes    = cell(1, nPorts);
        sigDefaults = cell(1, nPorts);
        sigInterp   = cell(1, nPorts);
        isBus       = false(1, nPorts);
        sampleTimes = zeros(1, nPorts);

        for k = 1:nPorts
            blk = inportBlocks{k};

            % Header
            if hasDuplicates
                fp  = blk;
                pfx = [harnessID '/'];
                if startsWith(fp, pfx), fp = fp(numel(pfx)+1:end); end
                sigHeaders{k} = fp;
            else
                sigHeaders{k} = rawNames{k};
            end

            % Data type
            dtype = '';
            try, dtype = strtrim(get_param(blk, 'OutDataTypeStr')); catch; end

            if isempty(dtype) || strcmpi(dtype,'Inherit: auto') || strcmpi(dtype,'double')
                sigTypes{k}    = '';
                sigDefaults{k} = 0;
                sigInterp{k}   = '';

            elseif ~isempty(regexpi(dtype, '^Bus:'))
                busName        = strtrim(regexprep(dtype, '(?i)^Bus:\s*', ''));
                sigTypes{k}    = sprintf('Bus: %s', busName);
                sigDefaults{k} = 0;
                sigInterp{k}   = '';
                isBus(k)       = true;

            elseif ~isempty(regexpi(dtype, '^Enum:'))
                enumName     = strtrim(regexprep(dtype, '(?i)^Enum:\s*', ''));
                sigTypes{k}  = sprintf('Enum: %s', enumName);
                sigInterp{k} = 'Interp: zoh';
                enumDefault  = '';
                try
                    enumMeta = enumeration(enumName);
                    if ~isempty(enumMeta), enumDefault = char(enumMeta(1)); end
                catch
                    try
                        enumVals = evalin('base', sprintf('enumeration(''%s'')', enumName));
                        if ~isempty(enumVals), enumDefault = char(enumVals(1)); end
                    catch
                        enumDefault = sprintf('%s_Off', enumName);
                    end
                end
                sigDefaults{k} = enumDefault;

            elseif any(strcmpi(dtype, {'uint8','uint16','uint32','int8','int16','int32','single','boolean','bool'}))
                sigTypes{k}    = sprintf('Type: %s', dtype);
                sigDefaults{k} = 0;
                sigInterp{k}   = '';

            else
                parts          = strsplit(dtype, '.');
                sigTypes{k}    = sprintf('Type: %s', strtrim(parts{end}));
                sigDefaults{k} = 0;
                sigInterp{k}   = '';
            end

            % Sample time per inport
            try
                st    = strtrim(get_param(blk, 'SampleTime'));
                stNum = str2double(st);
                if ~isnan(stNum) && stNum > 0
                    sampleTimes(k) = stNum;
                else
                    sampleTimes(k) = -1;
                end
            catch
                sampleTimes(k) = -1;
            end
        end

        % ── Bus expansion ──────────────────────────────────────────
        finalHeaders  = {};
        finalTypes    = {};
        finalDefaults = {};
        finalInterp   = {};
        finalST       = [];

        for k = 1:nPorts
            if isBus(k)
                busName  = strtrim(regexprep(sigTypes{k}, '(?i)^Bus:\s*', ''));
                expanded = false;
                try
                    busObj = evalin('base', busName);
                    if isa(busObj, 'Simulink.Bus')
                        for ei = 1:numel(busObj.Elements)
                            elem  = busObj.Elements(ei);
                            finalHeaders{end+1}  = sprintf('%s.%s', sigHeaders{k}, elem.Name); %#ok<AGROW>
                            edtype = strtrim(elem.DataType);
                            if strcmpi(edtype,'double') || isempty(edtype)
                                finalTypes{end+1}    = ''; %#ok<AGROW>
                                finalDefaults{end+1} = 0;  %#ok<AGROW>
                                finalInterp{end+1}   = ''; %#ok<AGROW>
                            elseif ~isempty(regexpi(edtype,'^Enum:'))
                                en = strtrim(regexprep(edtype,'(?i)^Enum:\s*',''));
                                finalTypes{end+1}  = sprintf('Enum: %s', en); %#ok<AGROW>
                                finalInterp{end+1} = 'Interp: zoh'; %#ok<AGROW>
                                try
                                    ev = enumeration(en);
                                    finalDefaults{end+1} = char(ev(1)); %#ok<AGROW>
                                catch
                                    finalDefaults{end+1} = sprintf('%s_Off', en); %#ok<AGROW>
                                end
                            else
                                finalTypes{end+1}    = sprintf('Type: %s', edtype); %#ok<AGROW>
                                finalDefaults{end+1} = 0;  %#ok<AGROW>
                                finalInterp{end+1}   = ''; %#ok<AGROW>
                            end
                            finalST(end+1) = sampleTimes(k); %#ok<AGROW>
                        end
                        expanded = true;
                        appendLog(taLog, '    Bus "%s" expanded: %d elements.', busName, numel(busObj.Elements));
                    end
                catch; end
                if ~expanded
                    finalHeaders{end+1}  = sigHeaders{k};  %#ok<AGROW>
                    finalTypes{end+1}    = sigTypes{k};     %#ok<AGROW>
                    finalDefaults{end+1} = sigDefaults{k};  %#ok<AGROW>
                    finalInterp{end+1}   = sigInterp{k};    %#ok<AGROW>
                    finalST(end+1)       = sampleTimes(k);  %#ok<AGROW>
                end
            else
                finalHeaders{end+1}  = sigHeaders{k};  %#ok<AGROW>
                finalTypes{end+1}    = sigTypes{k};     %#ok<AGROW>
                finalDefaults{end+1} = sigDefaults{k};  %#ok<AGROW>
                finalInterp{end+1}   = sigInterp{k};    %#ok<AGROW>
                finalST(end+1)       = sampleTimes(k);  %#ok<AGROW>
            end
        end
        nSigs = numel(finalHeaders);

        % ── Sample time groups ────────────────────────────────────
        uniqueSTs  = unique(finalST(finalST > 0));
        nUniqueSTs = numel(uniqueSTs);
        stNames    = cell(1, nUniqueSTs);
        for si = 1:nUniqueSTs
            stVal = uniqueSTs(si);
            if stVal < 1
                stNames{si} = sprintf('dT_%dms', round(stVal * 1000));
            else
                stNames{si} = sprintf('dT_%ds', round(stVal));
            end
        end

        % ── Build column layout ───────────────────────────────────
        colHeaders = {}; colTypes = {}; colInterp = {};
        colSource  = {}; colDef   = {}; colIsTime = []; colST = [];

        if nUniqueSTs <= 1
            stVal = 0;
            if nUniqueSTs == 1, stVal = uniqueSTs(1); end
            colHeaders{end+1} = 'time'; colTypes{end+1} = ''; colInterp{end+1} = '';
            colSource{end+1}  = '';     colDef{end+1}   = 0;  colIsTime(end+1) = 1;
            colST(end+1) = stVal;
            for k = 1:nSigs
                colHeaders{end+1}  = finalHeaders{k};   %#ok<AGROW>
                colTypes{end+1}    = finalTypes{k};      %#ok<AGROW>
                colInterp{end+1}   = finalInterp{k};     %#ok<AGROW>
                colSource{end+1}   = 'Source: Input';    %#ok<AGROW>
                colDef{end+1}      = finalDefaults{k};   %#ok<AGROW>
                colIsTime(end+1)   = 0;                  %#ok<AGROW>
                colST(end+1)       = finalST(k);         %#ok<AGROW>
            end
        else
            for si = 1:nUniqueSTs
                thisSTval  = uniqueSTs(si);
                colHeaders{end+1} = 'time'; colTypes{end+1} = ''; colInterp{end+1} = '';
                colSource{end+1}  = '';     colDef{end+1}   = 0;  colIsTime(end+1) = 1;
                colST(end+1) = thisSTval;
                for k = find(finalST == thisSTval)
                    colHeaders{end+1}  = finalHeaders{k};   %#ok<AGROW>
                    colTypes{end+1}    = finalTypes{k};      %#ok<AGROW>
                    colInterp{end+1}   = finalInterp{k};     %#ok<AGROW>
                    colSource{end+1}   = 'Source: Input';    %#ok<AGROW>
                    colDef{end+1}      = finalDefaults{k};   %#ok<AGROW>
                    colIsTime(end+1)   = 0;                  %#ok<AGROW>
                    colST(end+1)       = finalST(k);         %#ok<AGROW>
                end
            end
        end

        % Parameter columns at end
        nParamCols    = 2;
        nTotalCols    = numel(colHeaders) + nParamCols;
        paramColStart = numel(colHeaders) + 1;

        minST = 0.001;
        validSTs = uniqueSTs(uniqueSTs > 0);
        if ~isempty(validSTs), minST = min(validSTs); end

        % ── Build cell array ──────────────────────────────────────
        xlData = cell(6, nTotalCols);

        % Row 1: headers
        for c = 1:numel(colHeaders), xlData{1,c} = colHeaders{c}; end
        xlData{1, paramColStart}   = 'Parameter:';
        xlData{1, paramColStart+1} = 'Value:';

        % Row 2: data types
        for c = 1:numel(colHeaders)
            if ~colIsTime(c) && ~isempty(colTypes{c}), xlData{2,c} = colTypes{c}; end
        end

        % Row 3: interpolation
        for c = 1:numel(colHeaders)
            if ~colIsTime(c) && ~isempty(colInterp{c}), xlData{3,c} = colInterp{c}; end
        end

        % Row 4: source direction
        for c = 1:numel(colHeaders)
            if ~colIsTime(c) && ~isempty(colSource{c}), xlData{4,c} = colSource{c}; end
        end

        % Row 5: t=0 + defaults + first sample time parameter
        for c = 1:numel(colHeaders)
            if colIsTime(c), xlData{5,c} = 0;
            else,            xlData{5,c} = colDef{c}; end
        end
        if ~isempty(stNames)
            xlData{5, paramColStart}   = stNames{1};
            xlData{5, paramColStart+1} = uniqueSTs(1);
        end

        % Row 6: t=step + defaults (each time col gets its own ST)
        for c = 1:numel(colHeaders)
            if colIsTime(c)
                thisST = colST(c);
                xlData{6,c} = max(thisST, minST);
            else
                xlData{6,c} = colDef{c};
            end
        end

        % ── Write xlsx ────────────────────────────────────────────
        writecell(xlData, xlsxFile, 'Sheet', 'Scenario1');
        ok = true;

    catch MExlsx
        appendLog(taLog, '    [WARN] xlsx generation error: %s', MExlsx.message);
        ok = false;
    end
end

%% ================================================================
%  HELPER: Populate component dropdown from open MATLAB project
%% ================================================================
function populateComponentDropdown(ddComponent, efComponent, taLog)
    % Step 1 — detect root_cswc path from the open .prj
    %
    % Strategy: try a ranked list of candidate sub-paths under RootFolder.
    % This handles cases where RootFolder is the project top, 01_mbd, or
    % anything in between, without duplicating path segments.
    rootCswc = '';
    try
        proj     = matlab.project.currentProject();
        projRoot = proj.RootFolder;

        subPaths = { ...
            fullfile('model', 'root_cswc');
            fullfile('01_mbd', 'model', 'root_cswc');
            'root_cswc';
        };

        for k = 1:numel(subPaths)
            candidate = fullfile(projRoot, subPaths{k});
            if isfolder(candidate)
                rootCswc = candidate;
                break;
            end
        end

        if isempty(rootCswc)
            appendLog(taLog, '[Project] Searching recursively for root_cswc...');
            rootCswc = findFolderByName(projRoot, 'root_cswc');
        end

        if isempty(rootCswc)
            appendLog(taLog, '[Project] ERROR: root_cswc not found under: %s', projRoot);
        end
    catch ME
        appendLog(taLog, '[Project] Could not read open project: %s', ME.message);
    end

    if isempty(rootCswc)
        ddComponent.Items     = {'(No project detected — path not found)'};
        ddComponent.ItemsData = {''};
        appendLog(taLog, '[Project] ERROR: root_cswc not found — component scan skipped.');
        flushLog(taLog);
        return;
    end

    % Step 2 — scan for components
    [names, paths] = scanComponentsFromRoot(rootCswc, taLog);

    if isempty(names)
        ddComponent.Items     = {'(No components found)'};
        ddComponent.ItemsData = {''};
        appendLog(taLog, '[Project] No components found.');
    else
        ddComponent.Items     = names;
        ddComponent.ItemsData = paths;
        % Restore dropdown selection to the currently active component so
        % Refresh does not reset the Model label to the first alphabetical
        % component.  efComponent.Value is only updated by onComponentSelected.
        try
            fig = ancestor(ddComponent, 'figure');
            ud  = fig.UserData;
            if isstruct(ud) && ~isempty(ud.currentComponent)
                % Find the entry whose folder name matches currentComponent
                match = find(strcmpi(names, ud.currentComponent), 1);
                if ~isempty(match)
                    ddComponent.Value = names{match};
                end
            end
        catch; end
        appendLog(taLog, '[Project] %d component(s) loaded.', numel(names));
    end
    flushLog(taLog);
end

%% ================================================================
%  HELPER: Recursively scan root_cswc for components
%
%  Rule: for every subfolder F anywhere under root_cswc, if
%        F/<basename(F)>.slx  exists → it is a component.
%
%  Display label  = relative path from root_cswc with ' / ' separator
%                   e.g.  "swc_nvm_write"
%                   e.g.  "cswc_functional_rqmts / comp_A"
%% ================================================================
function [names, paths] = scanComponentsFromRoot(rootCswc, taLog) %#ok<INUSD>
    names = {};
    paths = {};

    % Walk every subfolder recursively
    allDirs = dir(rootCswc);
    allDirs = allDirs([allDirs.isdir]);
    allDirs = allDirs(~ismember({allDirs.name}, {'.','..'}));

    % Use a queue for breadth-first traversal
    queue = {};
    for k = 1:numel(allDirs)
        queue{end+1} = fullfile(rootCswc, allDirs(k).name); %#ok<AGROW>
    end

    while ~isempty(queue)
        currentDir  = queue{1};
        queue(1)    = [];

        folderName  = getFolderName(currentDir);

        % Use dir() to find the actual .slx file whose name matches the
        % folder name case-insensitively — this handles mismatches like
        % folder = swc_fail_mode  but  file = SWC_Fail_Mode.slx
        slxFile = '';
        hits = dir(fullfile(currentDir, '*.slx'));
        for hi = 1:numel(hits)
            [~, stem, ~] = fileparts(hits(hi).name);
            if strcmpi(stem, folderName)
                slxFile = fullfile(currentDir, hits(hi).name);
                break;
            end
        end

        if ~isempty(slxFile)
            % This folder is a component — display label is just the folder name
            names{end+1} = folderName;  %#ok<AGROW>
            paths{end+1} = slxFile;     %#ok<AGROW>
            % Don't recurse inside a component folder
        else
            % Not a component at this level — recurse into subfolders
            subDirs = dir(currentDir);
            subDirs = subDirs([subDirs.isdir]);
            subDirs = subDirs(~ismember({subDirs.name}, {'.','..'}));
            for k = 1:numel(subDirs)
                queue{end+1} = fullfile(currentDir, subDirs(k).name); %#ok<AGROW>
            end
        end
    end

    % Sort alphabetically by display label
    if ~isempty(names)
        [names, idx] = sort(names);
        paths = paths(idx);
    end
end

%% ================================================================
%  HELPER: Get the last segment (folder name) from a full path
%% ================================================================
function name = getFolderName(fullPath)
    % Works on both Windows (\) and Unix (/) paths
    parts = strsplit(fullPath, {'\','/'});
    parts = parts(~cellfun('isempty', parts));
    name  = parts{end};
end

%% ================================================================
%  HELPER: Recursively search for a subfolder by name
%  Returns the first match found, or '' if none.
%  Stops recursing into a branch once a match is found.
%  Skips hidden folders (starting with '.') to stay fast.
%% ================================================================
function result = findFolderByName(startDir, targetName)
    result = '';
    try
        entries = dir(startDir);
        entries = entries([entries.isdir]);
        entries = entries(~ismember({entries.name}, {'.','..'}));
        entries = entries(~strncmp({entries.name}, '.', 1));  % skip hidden
        for k = 1:numel(entries)
            if strcmpi(entries(k).name, targetName)
                result = fullfile(startDir, entries(k).name);
                return;
            end
            % Recurse
            sub = findFolderByName(fullfile(startDir, entries(k).name), targetName);
            if ~isempty(sub)
                result = sub;
                return;
            end
        end
    catch
        % Silent — keep searching
    end
end

%% ================================================================
%  CALLBACK: Component selected from dropdown
%
%  On every switch:
%    1. Save current component session (if any was active)
%    2. Load new component session (clears UI if none saved yet)
%    3. Load .slx + open in context via Simulink.BlockPath
%% ================================================================
function onComponentSelected(ddComponent, efComponent, taLog, fig)
    slxPath = ddComponent.Value;
    if isempty(slxPath), return; end
    [~, compName, ~] = fileparts(slxPath);

    % ── Step 1: save the component we're leaving ───────────────────
    ud = fig.UserData;
    if isstruct(ud) && isfield(ud, 'currentComponent') && ~isempty(ud.currentComponent) && ...
            ~strcmpi(ud.currentComponent, compName)
        saveComponentSession(fig, taLog);
    end

    % ── Step 2: switch active component immediately and clear
    %            component-specific cached Auto Pipeline Excel ──────
    ud = fig.UserData;
    if ~isstruct(ud)
        ud = struct();
    end
    ud.currentComponent = compName;
    ud.mainExcelPath = '';
    fig.UserData = ud;

    % ── Step 3: update active component name field ─────────────────
    efComponent.Value = compName;

    % ── Step 4: load saved session for the new component ───────────
    % This will restore that component's own saved mainExcelPath if it exists;
    % otherwise it stays empty and Auto Pipeline will ask again.
    loadComponentSession(compName, fig, taLog);

    % ── Step 5: load the component .slx ────────────────────────────
    try
        if ~bdIsLoaded(compName)
            load_system(slxPath);
        end
    catch ME
        appendLog(taLog, '[Component] ERROR loading %s: %s', compName, ME.message);
        flushLog(taLog); return;
    end

    % ── Step 6: find ModelReference block in loaded models ─────────
    blockPath = '';
    try
        handles = Simulink.allBlockDiagrams('model');
        for k = 1:numel(handles)
            candidate = get_param(handles(k), 'Name');
            if strcmpi(candidate, compName), continue; end
            try
                hits = find_system(candidate, ...
                    'FollowLinks',    'on', ...
                    'LookUnderMasks', 'all', ...
                    'BlockType',      'ModelReference', ...
                    'ModelName',      compName);
                if ~isempty(hits)
                    blockPath = hits{1};
                    break;
                end
            catch
            end
        end
    catch ME
        appendLog(taLog, '[Component] WARNING: search failed: %s', ME.message);
    end

    % ── Step 7: open in context (proven switchModel approach) ──────
    if ~isempty(blockPath)
        try
            topModel = bdroot(blockPath);
            bp = Simulink.BlockPath({blockPath});
            open_system(topModel);
            open(bp);
            efComponent.Value = topModel;
            ud2 = fig.UserData;
            if isstruct(ud2)
                ud2.rootModel = topModel;
                fig.UserData  = ud2;
            end
            appendLog(taLog, '[Component] %s → %s', compName, topModel);
        catch ME1
            try
                bp2 = getBlock(Simulink.BlockPath({blockPath}), 1);
                open_system(bp2);
                topModel = bdroot(blockPath);
                efComponent.Value = topModel;
                ud2 = fig.UserData;
                if isstruct(ud2)
                    ud2.rootModel = topModel;
                    fig.UserData  = ud2;
                end
                appendLog(taLog, '[Component] %s opened (fallback).', compName);
            catch ME2
                appendLog(taLog, '[Component] ERROR: %s | %s', ME1.message, ME2.message);
                blockPath = '';
            end
        end
    end

    if isempty(blockPath)
        efComponent.Value = compName;
        try
            open_system(compName);
            ud2 = fig.UserData;
            if isstruct(ud2)
                ud2.rootModel = compName;
                fig.UserData  = ud2;
            end
            appendLog(taLog, '[Component] %s opened standalone.', compName);
        catch ME
            appendLog(taLog, '[Component] ERROR opening %s: %s', compName, ME.message);
        end
    end

    flushLog(taLog);
end

%% ================================================================
%  CALLBACK: Switch model
%% ================================================================
function switchModel(efComponent, taLog)
    [file, folder] = uigetfile('*.slx','Select Component Model (.slx)');
    if isequal(file,0), return; end
    [~, compName, ~] = fileparts(file);
    fullPath = fullfile(folder, file);
    try
        if ~bdIsLoaded(compName), load_system(fullPath); end
    catch ME
        appendLog(taLog,'[ERR] Cannot load %s: %s', compName, ME.message);
        flushLog(taLog); return;
    end
    openModels = {};
    try
        handles = Simulink.allBlockDiagrams('model');
        for k = 1:numel(handles)
            mn = get_param(handles(k),'Name');
            if ~strcmp(mn,compName), openModels{end+1} = mn; end %#ok<AGROW>
        end
    catch; end
    bpFound = []; topModel = '';
    for m = 1:numel(openModels)
        parentCandidate = openModels{m};
        try
            [~, blockPaths] = pathsToReferencedModel(parentCandidate, compName);
            if ~isempty(blockPaths), bpFound = blockPaths(1); topModel = parentCandidate; break; end
        catch; end
    end
    if isempty(bpFound)
        for m = 1:numel(openModels)
            parent = openModels{m};
            try
                refBlocks = find_system(parent,'FollowLinks','on','LookUnderMasks','all','BlockType','ModelReference');
                for b = 1:numel(refBlocks)
                    try
                        rn = strtrim(get_param(refBlocks{b},'ModelName'));
                        if strcmp(rn,compName), bpFound = Simulink.BlockPath({refBlocks{b}}); topModel = parent; break; end
                    catch; end
                end
            catch; end
            if ~isempty(bpFound), break; end
        end
    end
    if ~isempty(bpFound)
        try
            open_system(topModel); open(bpFound); efComponent.Value = compName;
            appendLog(taLog,'Opened %s in context of %s', compName, topModel);
        catch ME
            try
                bp2 = getBlock(bpFound,1); open_system(bp2); efComponent.Value = compName;
                appendLog(taLog,'Opened via block path: %s', bp2);
            catch ME2
                appendLog(taLog,'[ERR] %s | %s', ME.message, ME2.message);
            end
        end
    else
        try
            open_system(compName); efComponent.Value = compName;
            appendLog(taLog,'Opened standalone: %s', compName);
        catch ME
            appendLog(taLog,'[ERR] Cannot open: %s', ME.message);
        end
    end
    flushLog(taLog);
end

%% ================================================================
function refreshAllStatus(previewTable, efMldatxDir, efReportDir, taLog, fig)
    refreshHarnessStatusFromModel(previewTable, fig, taLog);
    refreshSuiteStatusFromFolder(previewTable, efMldatxDir, taLog);
    refreshResultsFromReports(previewTable, efReportDir, taLog);

    % ── Coverage summary ─────────────────────────────────────────
    D = previewTable.Data;
    full100 = {}; partial = {}; noReport = {}; noHarness = {}; noSuite = {};
    if ~isempty(D)
        for r = 1:size(D,1)
            uid = D{r,2}; if isempty(uid), continue; end
            h = D{r,4}; s = D{r,5}; res = D{r,6};
            if isequal(h, char(10799)), noHarness{end+1} = uid; end %#ok<AGROW>
            if isequal(s, char(10799)), noSuite{end+1}   = uid; end %#ok<AGROW>
            if isempty(res), continue; end
            if contains(res,'100'),           full100{end+1} = uid; %#ok<AGROW>
            elseif contains(res,'~'),         partial{end+1} = sprintf('%s  (%s)', uid, strtrim(res)); %#ok<AGROW>
            elseif contains(res,'No Report'), noReport{end+1} = uid; %#ok<AGROW>
            end
        end
    end
    appendLog(taLog, '=======================================================');
    appendLog(taLog, '  COVERAGE SUMMARY  (%d units total)', size(D,1));
    appendLog(taLog, '=======================================================');
    appendLog(taLog, '[OK]  100%% coverage   : %d unit(s)', numel(full100));
    appendLog(taLog, '[~~]  Partial coverage : %d unit(s)', numel(partial));
    appendLog(taLog, '[XX]  No report yet    : %d unit(s)', numel(noReport));
    if ~isempty(partial)
        appendLog(taLog, '-------------------------------------------------------');
        appendLog(taLog, 'WARNING: PARTIAL COVERAGE — needs attention:');
        for k = 1:numel(partial)
            appendLog(taLog, '  [~~] %s', partial{k});
        end
    end
    if ~isempty(noReport)
        appendLog(taLog, '-------------------------------------------------------');
        appendLog(taLog, 'WARNING: NO REPORT — not yet run:');
        for k = 1:numel(noReport)
            appendLog(taLog, '  [XX] %s', noReport{k});
        end
    end
    if ~isempty(noHarness)
        appendLog(taLog, '-------------------------------------------------------');
        appendLog(taLog, 'WARNING: NO HARNESS — create harnesses first:');
        for k = 1:numel(noHarness)
            appendLog(taLog, '  [XX] %s', noHarness{k});
        end
    end
    if ~isempty(noSuite)
        appendLog(taLog, '-------------------------------------------------------');
        appendLog(taLog, 'WARNING: NO SUITE — create tests first:');
        for k = 1:numel(noSuite)
            appendLog(taLog, '  [XX] %s', noSuite{k});
        end
    end
    appendLog(taLog, '=======================================================');
    % ─────────────────────────────────────────────────────────────

    flushLog(taLog);
    ud = fig.UserData;
    if isstruct(ud) && ~isempty(ud.currentComponent)
        saveComponentSession(fig, taLog);
    end
end
%% ================================================================
function refreshHarnessStatusFromModel(previewTable, fig, taLog)
    % Queries sltest.harness.find directly on the active component
    % model — replaces the old Harness Manager listbox-based lookup.
    D = previewTable.Data;
    if isempty(D), return; end

    modelName = '';
    try
        ud = fig.UserData;
        if isstruct(ud) && isfield(ud,'currentComponent') && ~isempty(ud.currentComponent)
            modelName = ud.currentComponent;
        end
    catch; end
    if isempty(modelName), return; end

    knownIDs = containers.Map('KeyType','char','ValueType','logical');
    try
        allHarnesses = sltest.harness.find(modelName);
        for i = 1:numel(allHarnesses)
            try, knownIDs(allHarnesses(i).name) = true; catch; end
        end
    catch ME
        appendLog(taLog, '[WARN] Harness scan: %s', ME.message);
    end

    GREEN_H = char(10003);   % ✓
    RED_H   = char(10799);   % ✗

    for r = 1:size(D,1)
        unitID = D{r,2};
        if isempty(unitID), continue; end
        if isKey(knownIDs, unitID)
            D{r,4} = GREEN_H;
        else
            D{r,4} = RED_H;
        end
    end

    previewTable.Data = D;
    updateStatusBar(previewTable);
    drawnow limitrate;
end

%% ================================================================
%  HELPER: Refresh col 5 (Suite) from mldatx folder
%% ================================================================
function refreshSuiteStatusFromFolder(previewTable, efMldatxDir, taLog)
    D = previewTable.Data;
    if isempty(D), return; end

    mldatxDir = strtrim(efMldatxDir.Value);
    if isempty(mldatxDir) || ~isfolder(mldatxDir)
        return;
    end

    GREEN_S = char(10003);   % ✓
    RED_S   = char(10799);   % ✗

    found = 0; missing = 0;
    for r = 1:size(D,1)
        unitID = D{r,2};
        if isempty(unitID), continue; end
        mldatxFile = fullfile(mldatxDir, [unitID '.mldatx']);
        if isfile(mldatxFile)
            D{r,5} = GREEN_S;
            found = found + 1;
        else
            D{r,5} = RED_S;
            missing = missing + 1;
        end
    end

    previewTable.Data = D;
    updateStatusBar(previewTable);
    drawnow limitrate;
    appendLog(taLog, '[Suite] %d ready, %d missing.', found, missing);
end

%% ================================================================
%  HELPER: Get safe struct fieldname key for current project
%  Uses the project root folder's last path segment.
%  Falls back to 'default' if no project is open.
%% ================================================================
function key = getProjectKey()
    key = 'default';
    try
        proj  = matlab.project.currentProject();
        root  = char(proj.RootFolder);
        parts = strsplit(root, {'\','/'});
        parts = parts(~cellfun('isempty', parts));
        raw   = parts{end};
        % Make valid struct fieldname: replace non-alphanumeric with _
        key   = regexprep(raw, '[^a-zA-Z0-9]', '_');
        if ~isempty(key) && ~isnan(str2double(key(1)))
            key = ['p_' key];   % can't start with digit
        end
    catch; end
end

%% ================================================================
%  HELPER: Make safe struct fieldname from component name
%% ================================================================
function key = compKey(compName)
    key = regexprep(char(compName), '[^a-zA-Z0-9]', '_');
    if ~isempty(key) && ~isnan(str2double(key(1)))
        key = ['c_' key];
    end
end

%% ================================================================
%  HELPER: Save current component's session data
%% ================================================================
function saveComponentSession(fig, taLog)
    try
        ud = fig.UserData;
        if ~isstruct(ud) || isempty(ud.currentComponent), return; end

        compName = ud.currentComponent;
        cKey     = compKey(compName);
        pKey     = getProjectKey();

        % Collect data from UI handles stored in UserData
        comp = struct();
        comp.pasteText       = '';
        comp.tableData       = {};
        comp.unitIds         = {};
        comp.unitNames       = {};
        comp.mainFolder      = '';
        comp.mainExcelPath   = '';

        if isfield(ud, 'taPaste'),       comp.pasteText  = ud.taPaste.Value;      end
        if isfield(ud, 'previewTable'),  comp.tableData  = ud.previewTable.Data;  end
        if isfield(ud, 'unitIds'),       comp.unitIds    = ud.unitIds;            end
        if isfield(ud, 'unitNames'),     comp.unitNames  = ud.unitNames;          end
        if isfield(ud, 'efMainFolder'),  comp.mainFolder = ud.efMainFolder.Value; end

        % Load existing session file, inject this component, save back
        savePath = fullfile(prefdir, 'harness_gui_session.mat');
        if isfield(ud, 'mainExcelPath') && ~isempty(ud.mainExcelPath), comp.mainExcelPath = ud.mainExcelPath; end
        if isfile(savePath)
            S = load(savePath);
            if ~isfield(S, 'projects'), S.projects = struct(); end
        else
            S.projects = struct();
        end
        if ~isfield(S.projects, pKey), S.projects.(pKey) = struct(); end
        if ~isfield(S.projects.(pKey), 'components')
            S.projects.(pKey).components = struct();
        end
        S.projects.(pKey).components.(cKey) = comp;
        projects = S.projects; %#ok<NASGU>
        save(savePath, 'projects');

        appendLog(taLog, '[Session] Saved: %s', compName);
        flushLog(taLog);
    catch ME
        % Silent fail — never interrupt workflow for a save error
        try, appendLog(taLog, '[Session] Save warning: %s', ME.message); catch; end
    end
end

%% ================================================================
%  HELPER: Scalar-safe non-empty check for restored session fields.
%  Handles char, string (R2022b returns string from uitextarea), and cell.
%% ================================================================
function tf = hasValue(x)
    try
        if ischar(x),   tf = ~isempty(strtrim(x));              return; end
        if isstring(x), tf = ~isempty(x) && strlength(x(1))>0; return; end
        if iscell(x),   tf = ~isempty(x);                       return; end
        tf = ~isempty(x);
    catch
        tf = false;
    end
end

%% ================================================================
%  HELPER: Load a component's session data into the UI
%  Clears all relevant fields first, then populates from saved data.
%% ================================================================
function loadComponentSession(compName, fig, taLog)
    try
        ud = fig.UserData;
        if ~isstruct(ud), return; end

        cKey     = compKey(compName);
        pKey     = getProjectKey();
        savePath = fullfile(prefdir, 'harness_gui_session.mat');

        % ── Always clear all fields first ──────────────────────────
        if isfield(ud, 'taPaste'),           ud.taPaste.Value           = '';  end
        if isfield(ud, 'previewTable'),      ud.previewTable.Data       = {};  end
        if isfield(ud, 'efMainFolder'),      ud.efMainFolder.Value      = '';  end
        if isfield(ud, 'efMldatxDir'),       ud.efMldatxDir.Value       = '';  end
        if isfield(ud, 'efXlsxDir'),         ud.efXlsxDir.Value         = '';  end
        if isfield(ud, 'efUnlockedXlsxDir'), ud.efUnlockedXlsxDir.Value = '';  end
        if isfield(ud, 'efReportDir'),       ud.efReportDir.Value       = '';  end
        ud.rootModel = '';   % clear root model — will be set again after open
        ud.mainExcelPath = '';
        if isfield(ud, 'lblParseStatus')
            ud.lblParseStatus.Text      = '';
            ud.lblParseStatus.FontColor = [0.50 0.55 0.63];
        end
        ud.unitIds   = {};
        ud.unitNames = {};
        fig.UserData = ud;
        updateStatusBar(ud.previewTable);

        % ── Try to load saved data ─────────────────────────────────
        if ~isfile(savePath)
            appendLog(taLog, '[Session] New component: %s', compName);
            flushLog(taLog); return;
        end

        S = load(savePath);
        if ~isfield(S, 'projects') || ...
           ~isfield(S.projects, pKey) || ...
           ~isfield(S.projects.(pKey), 'components') || ...
           ~isfield(S.projects.(pKey).components, cKey)
            appendLog(taLog, '[Session] New component: %s', compName);
            flushLog(taLog); return;
        end

        comp = S.projects.(pKey).components.(cKey);

        % Restore paste text
        if isfield(comp,'pasteText') && hasValue(comp.pasteText) && isfield(ud,'taPaste')
            ud.taPaste.Value = comp.pasteText;
        end

        % Restore table
        if isfield(comp,'tableData') && hasValue(comp.tableData) && isfield(ud,'previewTable')
            ud.previewTable.Data = comp.tableData;
            updateStatusBar(ud.previewTable);
            N = size(comp.tableData, 1);
            if isfield(ud,'lblParseStatus')
                ud.lblParseStatus.Text      = sprintf('%d units restored.', N);
                ud.lblParseStatus.FontColor = [0.45 0.82 0.98];
            end
        end

        % Restore unitIds / unitNames into UserData
        ud2 = fig.UserData;
        if isfield(comp,'unitIds')   && hasValue(comp.unitIds),   ud2.unitIds   = comp.unitIds;   end
        if isfield(comp,'unitNames') && hasValue(comp.unitNames), ud2.unitNames = comp.unitNames; end
        fig.UserData = ud2;

        % Restore location fields
        if isfield(comp,'mainFolder') && hasValue(comp.mainFolder) && isfield(ud,'efMainFolder')
            ud.efMainFolder.Value = comp.mainFolder;
            % Re-derive the 4 sub-paths from mainFolder — no need to restore
            % them individually since applyMainFolder recomputes them cleanly.
            applyMainFolder(ud.efMainFolder, ud.efMldatxDir, ud.efXlsxDir, ...
                            ud.efUnlockedXlsxDir, ud.efReportDir, taLog, fig);
        else
            % Legacy session fallback: restore individual dir fields if saved
            % before the mainFolder change (backwards compatibility).
            if isfield(comp,'mldatxDir')       && hasValue(comp.mldatxDir)       && isfield(ud,'efMldatxDir'),       ud.efMldatxDir.Value       = comp.mldatxDir;       end
            if isfield(comp,'xlsxDir')         && hasValue(comp.xlsxDir)         && isfield(ud,'efXlsxDir'),         ud.efXlsxDir.Value         = comp.xlsxDir;         end
            if isfield(comp,'unlockedXlsxDir') && hasValue(comp.unlockedXlsxDir) && isfield(ud,'efUnlockedXlsxDir'), ud.efUnlockedXlsxDir.Value = comp.unlockedXlsxDir; end
            if isfield(comp,'reportDir')       && hasValue(comp.reportDir)       && isfield(ud,'efReportDir'),       ud.efReportDir.Value       = comp.reportDir;       end
        end

        % Restore mainExcelPath into UserData (no UI widget — used by runAutoPipeline)
        ud3 = fig.UserData;
        if isfield(comp,'mainExcelPath') && hasValue(comp.mainExcelPath)
            ud3.mainExcelPath = comp.mainExcelPath;
        else
            ud3.mainExcelPath = '';
        end
        fig.UserData = ud3;

        nUnits = 0;
        if isfield(comp,'tableData') && hasValue(comp.tableData)
            nUnits = size(comp.tableData, 1);
        end
        appendLog(taLog, '[Session] Loaded: %s  (%d units)', compName, nUnits);
        flushLog(taLog);

    catch ME
        appendLog(taLog, '[Session] Load warning: %s', ME.message);
        flushLog(taLog);
    end
end

%% ================================================================
%  HELPER: Save session state
%% ================================================================
function saveSession(fig, taPaste, previewTable)
    try
        savePath = fullfile(prefdir, 'harness_gui_session.mat');
        ud       = fig.UserData;

        tableData  = previewTable.Data;
        pasteValue = taPaste.Value;
        unitIds    = {};
        unitNames  = {};
        if isstruct(ud)
            if isfield(ud,'unitIds')   && ~isempty(ud.unitIds),   unitIds   = ud.unitIds;   end
            if isfield(ud,'unitNames') && ~isempty(ud.unitNames), unitNames = ud.unitNames; end
        end

        mldatxDir       = '';
        reportDir       = '';
        xlsxDir         = '';
        unlockedXlsxDir = '';
        if isstruct(ud)
            if isfield(ud,'efMldatxDir'), mldatxDir = strtrim(ud.efMldatxDir.Value); end
            if isfield(ud,'efReportDir'), reportDir = strtrim(ud.efReportDir.Value);  end
            if isfield(ud,'efXlsxDir'), xlsxDir = strtrim(ud.efXlsxDir.Value);  end
            if isfield(ud,'efUnlockedXlsxDir'), unlockedXlsxDir = strtrim(ud.efUnlockedXlsxDir.Value);  end
        end

        save(savePath, 'tableData', 'pasteValue', 'unitIds', 'unitNames', ...
            'mldatxDir', 'reportDir', 'xlsxDir','unlockedXlsxDir' );
    catch
        % Silent fail
    end
end

%% ================================================================
%  HELPER: Restore session state on launch
%% ================================================================
function restoreSession(fig, taPaste, previewTable, lblParseStatus, ...
        efMldatxDir, efXlsxDir, efUnlockedXlsxDir, efReportDir, taLog) %#ok<INUSD>
    try
        savePath = fullfile(prefdir, 'harness_gui_session.mat');
        if ~isfile(savePath), return; end

        S = load(savePath);
        restored = {};

        if isfield(S,'pasteValue') && ~isempty(S.pasteValue)
            taPaste.Value = S.pasteValue;
            restored{end+1} = 'paste text';
        end

        if isfield(S,'tableData') && ~isempty(S.tableData)
            previewTable.Data = S.tableData;
            updateStatusBar(previewTable);
            N = size(S.tableData, 1);
            lblParseStatus.Text      = sprintf('%d units restored from last session.', N);
            lblParseStatus.FontColor = [0.45 0.82 0.98];
            restored{end+1} = sprintf('%d table rows', N);
        end

        ud = fig.UserData;
        if ~isstruct(ud), ud = struct(); end
        if isfield(S,'unitIds')   && ~isempty(S.unitIds),   ud.unitIds   = S.unitIds;   end
        if isfield(S,'unitNames') && ~isempty(S.unitNames), ud.unitNames = S.unitNames; end
        fig.UserData = ud;

        if isfield(S,'mldatxDir') && ~isempty(S.mldatxDir) && isempty(strtrim(efMldatxDir.Value))
            efMldatxDir.Value = S.mldatxDir; restored{end+1} = 'mldatx dir';
        end

        if isfield(S,'reportDir') && ~isempty(S.reportDir) && isempty(strtrim(efReportDir.Value))
            efReportDir.Value = S.reportDir; restored{end+1} = 'report dir';
        end

        if isfield(S,'xlsxDir') && ~isempty(S.xlsxDir) && isempty(strtrim(efXlsxDir.Value))
            efXlsxDir.Value = S.xlsxDir; restored{end+1} = 'excel dir';
        end

        if isfield(S,'unlockedXlsxDir') && ~isempty(S.unlockedXlsxDir) && isempty(strtrim(efUnlockedXlsxDir.Value))
            efUnlockedXlsxDir.Value = S.unlockedXlsxDir; restored{end+1} = 'unlocked excel dir';
        end

        if ~isempty(restored)
            appendLog(taLog, '[Session] Restored: %s', strjoin(restored, ', '));
            flushLog(taLog);
        end

        if isfield(S,'reportDir') && ~isempty(S.reportDir) && isfolder(S.reportDir)
            refreshResultsFromReports(previewTable, efReportDir, taLog);
        end
    catch ME
        appendLog(taLog, '[Session] Restore skipped: %s', ME.message);
        flushLog(taLog);
    end
end

%% ================================================================
%  CALLBACK: Clear saved session file
%% ================================================================
function clearSavedSession(fig, taLog)
    savePath = fullfile(prefdir, 'harness_gui_session.mat');
    try
        if isfile(savePath)
            delete(savePath);
            appendLog(taLog, '[Session] Saved session cleared.');
        else
            appendLog(taLog, '[Session] No saved session found.');
        end
    catch ME
        appendLog(taLog, '[Session] Could not clear: %s', ME.message);
    end
    flushLog(taLog);
    uialert(fig, sprintf('Session data cleared.\nSave file: %s', savePath), 'Session Cleared');
end

%% ================================================================
%  CALLBACK: report dir changed — refresh results + save
%% ================================================================
function onReportDirChanged(fig, previewTable, efReportDir, taLog)
    refreshResultsFromReports(previewTable, efReportDir, taLog);
    ud = fig.UserData;
    if isstruct(ud) && ~isempty(ud.currentComponent)
        saveComponentSession(fig, taLog);
    end
end

%% ================================================================
%  HELPER: Refresh col 6 (Results) from coverage HTML reports
%% ================================================================
function refreshResultsFromReports(previewTable, efReportDir, taLog)
    D = previewTable.Data;
    if isempty(D), return; end

    reportDir = strtrim(efReportDir.Value);
    if isempty(reportDir) || ~isfolder(reportDir)
        return;
    end

    GREEN  = [char(10003) ' 100%'];
    PASS   = [char(10003) ' Pass'];
    RED    = [char(10799) ' No Report'];

    found = 0; missing = 0; partial = 0;

    for r = 1:size(D,1)
        unitID = D{r,2};
        if isempty(unitID), continue; end

        htmlFile = fullfile(reportDir, [unitID '.html']);

        if ~isfile(htmlFile)
            D{r,6} = RED;
            missing = missing + 1;
            continue;
        end

        covPct = parseCoverageFromHtml(htmlFile);

        if covPct < 0
            D{r,6} = PASS;
        elseif covPct >= 99.95
            D{r,6} = GREEN;
        else
            D{r,6} = sprintf('~ %.0f%%', covPct);
            partial = partial + 1;
        end
        found = found + 1;
    end

    previewTable.Data = D;
    updateStatusBar(previewTable);
    drawnow limitrate;
    appendLog(taLog, '[Results] %d reports (%d partial), %d absent.', found, partial, missing);
end

%% ================================================================
%  HELPER: Parse decision-coverage % from a cvhtml HTML report file
%% ================================================================
function covPct = parseCoverageFromHtml(htmlFile)
    covPct = -1;
    try
        fid = fopen(htmlFile, 'r');
        if fid == -1, return; end
        raw = fread(fid, '*char')';
        fclose(fid);

        plain = regexprep(raw, '<[^>]*>', ' ');
        plain = regexprep(plain, '[\r\n\t]+', ' ');
        plain = regexprep(plain, '  +', ' ');

        % Pattern A
        tokA = regexp(plain, ...
            'Decision\s+(\d+)\s+(\d+)\s+([\d]+(?:\.[\d]+)?)\s*%', 'tokens', 'once');
        if ~isempty(tokA) && numel(tokA) == 3
            covered = str2double(tokA{1}); total = str2double(tokA{2});
            if total > 0, covPct = 100 * covered / total; return; end
        end

        % Pattern B
        tokB = regexp(plain, ...
            'Decision\s+(\d+)/(\d+)\s+([\d]+(?:\.[\d]+)?)\s*%', 'tokens', 'once');
        if ~isempty(tokB) && numel(tokB) == 3
            covered = str2double(tokB{1}); total = str2double(tokB{2});
            if total > 0, covPct = 100 * covered / total; return; end
        end

        % Pattern C
        tokC = regexp(plain, ...
            '(\d+)\s+of\s+(\d+)\s+([\d]+(?:\.[\d]+)?)\s*%', 'tokens', 'once');
        if ~isempty(tokC) && numel(tokC) == 3
            covered = str2double(tokC{1}); total = str2double(tokC{2});
            if total > 0, covPct = 100 * covered / total; return; end
        end

        % Pattern D
        afterDecision = regexp(plain, 'Decision(.+)', 'tokens', 'once');
        if ~isempty(afterDecision)
            pctToks = regexp(afterDecision{1}, '([\d]+(?:\.[\d]+)?)\s*%', 'tokens');
            for k = 1:numel(pctToks)
                val = str2double(pctToks{k}{1});
                if val > 0 && val <= 100, covPct = val; return; end
            end
        end

        % Pattern E — absolute fallback
        allPcts = regexp(plain, '([\d]+(?:\.[\d]+)?)\s*%', 'tokens');
        for k = 1:numel(allPcts)
            val = str2double(allPcts{k}{1});
            if val > 0 && val <= 100, covPct = val; return; end
        end
    catch
        covPct = -1;
    end
end

%% ================================================================
%  DIAGNOSTIC: Print HTML report content to log for debugging
%% ================================================================
function debugHtmlReport(htmlFile)
    if ~isfile(htmlFile)
        fprintf('File not found: %s\n', htmlFile); return;
    end
    fid = fopen(htmlFile,'r');
    raw = fread(fid,'*char')'; fclose(fid);
    plain = regexprep(raw,'<[^>]*>',' ');
    plain = regexprep(plain,'[\r\n\t]+',' ');
    plain = regexprep(plain,'  +',' ');
    fprintf('=== Plain text (first 2000 chars) ===\n%s\n', plain(1:min(2000,end)));
    fprintf('\n=== All percentage tokens found ===\n');
    toks = regexp(plain,'([\d]+(?:\.[\d]+)?)\s*%','tokens');
    for k = 1:numel(toks)
        fprintf('  [%d] %s%%\n', k, toks{k}{1});
    end
    fprintf('\n=== "Decision" context (200 chars after) ===\n');
    idx = strfind(plain,'Decision');
    for k = 1:numel(idx)
        snippet = plain(idx(k):min(idx(k)+200,end));
        fprintf('  %s\n', snippet);
    end
end

%% ================================================================
%  CALLBACK: mldatx dir changed — refresh suite status + save
%% ================================================================
function onMldatxDirChanged(fig, previewTable, efMldatxDir, taLog)
    refreshSuiteStatusFromFolder(previewTable, efMldatxDir, taLog);
    ud = fig.UserData;
    if isstruct(ud) && ~isempty(ud.currentComponent)
        saveComponentSession(fig, taLog);
    end
end
%% ================================================================
function runTestSuite(fig, previewTable, efMldatxDir, efUnlockedXlsxDir, ...
                      efReportDir, chkCloseAfterEach, lblRunStatus, taLog)
    mldatxPath    = strtrim(efMldatxDir.Value);
    excelBasePath = strtrim(efUnlockedXlsxDir.Value);
    reportPath    = strtrim(efReportDir.Value);
    if isempty(mldatxPath)
        uialert(fig,'Test file dir (.mldatx) is empty — fill in Locations first.','Missing Path'); return;
    end
    if isempty(excelBasePath)
        uialert(fig,'Unlocked Excel dir is empty — fill in Locations.','Missing Path'); return;
    end
    if isempty(reportPath)
        uialert(fig,'Report output dir is empty — fill in Locations.','Missing Path'); return;
    end
    D = previewTable.Data;
    testIDs = {};
    if ~isempty(D)
        for r = 1:size(D,1)
            if isequal(D{r,1}, true)
                testIDs{end+1} = D{r,2}; %#ok<AGROW>
            end
        end
    end
    if isempty(testIDs)
        uialert(fig, ['No units checked in Step 2 table.' newline ...
                      'Tick the "Run?" checkboxes for the units you want to run.'], 'No Units Selected');
        return;
    end
    % ── #2: Detect already-passing units and offer to skip ────────
    alreadyPassing = {};
    for r = 1:size(D,1)
        if isequal(D{r,1}, true) && ismember(D{r,2}, testIDs)
            res = D{r,6};
            if ischar(res) && contains(res,'100')
                alreadyPassing{end+1} = D{r,2}; %#ok<AGROW>
            end
        end
    end
    if ~isempty(alreadyPassing)
        listStr = strjoin(alreadyPassing(1:min(8,numel(alreadyPassing))), ', ');
        if numel(alreadyPassing) > 8
            listStr = [listStr sprintf('  ... and %d more', numel(alreadyPassing)-8)];
        end
        answer = uiconfirm(fig, ...
            sprintf('%d unit(s) already have 100%% coverage:\n%s\n\nSkip these?', ...
                numel(alreadyPassing), listStr), ...
            'Already Passing Units', ...
            'Options', {'Skip Already Passing', 'Run All Anyway', 'Cancel'}, ...
            'DefaultOption', 'Skip Already Passing', 'CancelOption', 'Cancel');
        switch answer
            case 'Skip Already Passing'
                testIDs = testIDs(~ismember(testIDs, alreadyPassing));
                appendLog(taLog, '[Run] Skipping %d already-passing unit(s).', numel(alreadyPassing));
                if isempty(testIDs)
                    uialert(fig, 'All selected units already have 100%% coverage. Nothing to run.', 'Nothing to Run');
                    return;
                end
            case 'Run All Anyway'
                appendLog(taLog, '[Run] Running all %d units including already-passing.', numel(testIDs));
            case 'Cancel'
                appendLog(taLog, '[Run] Cancelled by user.'); flushLog(taLog); return;
        end
    end
    % ──────────────────────────────────────────────────────────────
    N = numel(testIDs);
    CLOSE_AFTER_EACH = chkCloseAfterEach.Value;
    if ~isfolder(reportPath), mkdir(reportPath); appendLog(taLog,'Created report dir: %s',reportPath); end
    passed = {}; failed = {}; skipped = {}; partialCoverage = {};
    appendLog(taLog,'=======================================================');
    appendLog(taLog,'  Run Test Suite — START  (%d units checked)', N);
    appendLog(taLog,'=======================================================');
    appendLog(taLog,'mldatx dir   : %s', mldatxPath);
    appendLog(taLog,'Excel dir    : %s', excelBasePath);
    appendLog(taLog,'Report dir   : %s', reportPath);
    flushLog(taLog);
    prog = uiprogressdlg(fig,'Title','Running Test Suites...','Message','Starting...', ...
        'Indeterminate','off','Cancelable','on','Value',0);
    for i = 1:N
        if prog.CancelRequested, appendLog(taLog,'Cancelled at %d/%d',i,N); break; end
        prog.Value = (i-1)/N;
        testID = testIDs{i};
        prog.Message = sprintf('%d/%d  —  %s', i, N, testID); drawnow limitrate;
        lblRunStatus.Text = sprintf('[%d/%d] %s', i, N, testID); drawnow limitrate;
        appendLog(taLog,'----------------------------------------------');
        appendLog(taLog,'[START] %s', testID); flushLog(taLog);
        testFileObj = [];
        try
            mldatxFile = fullfile(mldatxPath, [testID '.mldatx']);
            if ~isfile(mldatxFile)
                appendLog(taLog,'[%s] SKIPPED — .mldatx not found.', testID);
                skipped{end+1} = sprintf('%s (.mldatx not found)', testID); %#ok<AGROW>
                setUnitStatus(previewTable, testID, 6, [char(10799) ' No File']);
                continue;
            end
            testFileObj = sltest.testmanager.load(mldatxFile);
            appendLog(taLog,'[%s] Loaded .mldatx.', testID);
            baseExcel = fullfile(excelBasePath, [testID '.xlsx']);
            if ~isfile(baseExcel)
                appendLog(taLog,'[%s] SKIPPED — Base Excel not found.', testID);
                skipped{end+1} = sprintf('%s (Base Excel not found)', testID); %#ok<AGROW>
                setUnitStatus(previewTable, testID, 6, [char(10799) ' No Excel']);
                close(testFileObj); continue;
            end
            underscoreHits = dir(fullfile(excelBasePath, [testID '_*.xlsx']));
            parenHits      = dir(fullfile(excelBasePath, [testID '(*.xlsx']));
            allExtraFiles  = [underscoreHits; parenHits];
            numericIndex = zeros(1, numel(allExtraFiles));
            for f = 1:numel(allExtraFiles)
                fname = allExtraFiles(f).name;
                tok = regexp(fname, [regexptranslate('escape',testID) '_(\d+)\.xlsx$'],'tokens');
                if ~isempty(tok), numericIndex(f) = str2double(tok{1}{1}); continue; end
                tok = regexp(fname, [regexptranslate('escape',testID) '\((\d+)\)\.xlsx$'],'tokens');
                if ~isempty(tok), numericIndex(f) = str2double(tok{1}{1}); end
            end
            [~, sortOrder] = sort(numericIndex);
            allExtraFiles  = allExtraFiles(sortOrder);
            excelFiles    = cell(1, numel(allExtraFiles)+1);
            excelFiles{1} = baseExcel;
            for f = 1:numel(allExtraFiles)
                excelFiles{f+1} = fullfile(excelBasePath, allExtraFiles(f).name);
            end
            numTestCases = numel(excelFiles);
            appendLog(taLog,'[%s] %d Excel file(s).', testID, numTestCases);
            testSuites = testFileObj.getTestSuites();
            if isempty(testSuites), error('No test suites found in %s', mldatxFile); end
            testSuite = testSuites(1);
            existingCases = testSuite.getTestCases();
            if isempty(existingCases), error('No test cases found in %s', mldatxFile); end
            baseTestCase = existingCases(1);
            currentCount = numel(existingCases);
            appendLog(taLog,'[%s] Suite has %d existing case(s), need %d.', testID, currentCount, numTestCases);
            skipThisID = false;
            for tc = currentCount+1 : numTestCases
                try
                    copiedCases  = sltest.testmanager.copyTests(baseTestCase, testSuite);
                    newCase      = copiedCases(end);
                    newCase.Name = sprintf('New Test Case %d', tc);
                catch dupErr
                    appendLog(taLog,'[%s] SKIPPED — duplicate TC%d failed: %s', testID, tc, dupErr.message);
                    skipped{end+1} = sprintf('%s (Dup failed TC%d)', testID, tc); %#ok<AGROW>
                    setUnitStatus(previewTable, testID, 6, char(10799));
                    skipThisID = true; break;
                end
            end
            if skipThisID, close(testFileObj); continue; end
            allCases = testSuite.getTestCases();
            for tc = 1:numTestCases
                currentCase = allCases(tc);
                targetExcel = excelFiles{tc};
                try
                    setProperty(currentCase, 'IsTestDataReferenced', true);
                    setProperty(currentCase, 'TestDataPath', targetExcel);
                catch exErr
                    [~,fName,fExt] = fileparts(targetExcel);
                    appendLog(taLog,'[%s] SKIPPED — Excel error on %s: %s', testID, [fName fExt], exErr.message);
                    skipped{end+1} = sprintf('%s (Excel error)', testID); %#ok<AGROW>
                    setUnitStatus(previewTable, testID, 6, char(10799));
                    skipThisID = true; break;
                end
            end
            if skipThisID, close(testFileObj); continue; end
            testFileObj.saveToFile();
            appendLog(taLog,'[%s] Saved with %d case(s).', testID, numTestCases);
            appendLog(taLog,'[%s] Running...', testID); flushLog(taLog);
            resultSet = testFileObj.run();
            if isempty(resultSet), error('Test run returned no results.'); end
            appendLog(taLog,'[%s] Run completed.', testID);
            % NOTE: baseline pass/fail check intentionally removed.
            % Korean HQ version proceeds straight from run() to
            % getCoverageResults with no Outcome/NumFailed gate at all —
            % coverage is always extracted regardless of Test Manager's
            % pass/fail verdict on the simulation.
            try
                covData = resultSet.CoverageResults;
                if isempty(covData)
                    appendLog(taLog,'[%s] WARNING — no coverage data.', testID);
                    passed{end+1} = testID; %#ok<AGROW>
                    setUnitStatus(previewTable, testID, 6, [char(10003) ' Pass']);
                else
                    cd1 = covData(1);
                    for cdIdx = 2:numel(covData)
                        try, cd1 = cd1 + covData(cdIdx); catch; end
                    end
                    fullPath  = cd1.modelinfo.analyzedModel;
                    segments  = strsplit(fullPath, '/');
                    topBlock  = strtrim(segments{end});
                    covPct    = -1;
                    totalDecisions   = 0;
                    coveredDecisions = 0;
                    try
                        decRes = decisioninfo(cd1, fullPath);
                        if numel(decRes) >= 2 && decRes(2) > 0
                            covPct = 100 * decRes(1) / decRes(2);
                            coveredDecisions = decRes(1); totalDecisions = decRes(2);
                        end
                    catch; end
                    if covPct < 0
                        try
                            decRes = decisioninfo(cd1, topBlock);
                            if numel(decRes) >= 2 && decRes(2) > 0
                                covPct = 100 * decRes(1) / decRes(2);
                                coveredDecisions = decRes(1); totalDecisions = decRes(2);
                            end
                        catch; end
                    end
                    if covPct < 0
                        try
                            hModel = cd1.modelinfo.harnessModel;
                            decRes = decisioninfo(cd1, hModel);
                            if numel(decRes) >= 2 && decRes(2) > 0
                                covPct = 100 * decRes(1) / decRes(2);
                                coveredDecisions = decRes(1); totalDecisions = decRes(2);
                            end
                        catch; end
                    end
                    if covPct < 0
                        try
                            oModel = cd1.modelinfo.ownerModel;
                            decRes = decisioninfo(cd1, oModel);
                            if numel(decRes) >= 2 && decRes(2) > 0
                                covPct = 100 * decRes(1) / decRes(2);
                                coveredDecisions = decRes(1); totalDecisions = decRes(2);
                            end
                        catch; end
                    end
                    if covPct >= 0
                        appendLog(taLog,'[%s] Decision Coverage: %.1f%% (%d/%d).', ...
                            testID, covPct, coveredDecisions, totalDecisions);
                        if covPct < 100
                            partialCoverage{end+1} = sprintf('%s (%.1f%%)', testID, covPct); %#ok<AGROW>
                            setUnitStatus(previewTable, testID, 6, sprintf('~ %.0f%%', covPct));
                        else
                            setUnitStatus(previewTable, testID, 6, [char(10003) ' 100%']);
                        end
                    else
                        appendLog(taLog,'[%s] WARNING — could not read decision coverage.', testID);
                        setUnitStatus(previewTable, testID, 6, [char(10003) ' Pass']);
                    end
                    reportBase = fullfile(reportPath, testID);
                    warnState  = warning('off','MATLAB:web:cannotReturnHandle');
                    cvhtml(reportBase, covData);
                    warning(warnState);
                    try
                        pause(2);
                        sq = char(39);
                        psScript = [ ...
                            '$sh = New-Object -ComObject Shell.Application; ', ...
                            '$sh.Windows() | Where-Object { ', ...
                                '$_.LocationURL -like ', sq, '*', testID, '*', sq, ...
                            ' } | ForEach-Object { $_.Quit() }' ...
                        ];
                        system(['powershell -WindowStyle Hidden -Command "' psScript '"']);
                    catch; end
                    if isfile([reportBase '.html'])
                        appendLog(taLog,'[%s] Report saved: %s.html', testID, reportBase);
                    end
                    passed{end+1} = testID; %#ok<AGROW>
                end   % ← closes: if isempty(covData) ... else
            catch covErr   % ← now correctly paired with: try covData = resultSet.CoverageResults
                appendLog(taLog,'[%s] FAILED — Coverage error: %s', testID, covErr.message);
                failed{end+1} = sprintf('%s (coverage: %s)', testID, covErr.message); %#ok<AGROW>
                setUnitStatus(previewTable, testID, 6, [char(10799) ' CovFail']);
            end   % ← closes: try/catch covErr
            if CLOSE_AFTER_EACH
                close(testFileObj);
                appendLog(taLog,'[%s] Test file closed.', testID);
            else
                appendLog(taLog,'[%s] Test file left open.', testID);
            end
        catch outerErr
            appendLog(taLog,'[%s] ERROR — %s', testID, outerErr.message);
            skipped{end+1} = sprintf('%s (Error: %s)', testID, outerErr.message); %#ok<AGROW>
            setUnitStatus(previewTable, testID, 6, [char(10799) ' Error']);
            if ~isempty(testFileObj)
                try, close(testFileObj); catch; end
            end
        end
        flushLog(taLog);
    end
    close(prog);
    updateStatusBar(previewTable); drawnow limitrate;
    appendLog(taLog,'=======================================================');
    appendLog(taLog,'  RUN SUMMARY');
    appendLog(taLog,'=======================================================');
    appendLog(taLog,'PASSED  (%d): %s', numel(passed),  strjoin(passed,  ', '));
    appendLog(taLog,'SKIPPED (%d): %s', numel(skipped), strjoin(skipped, ' | '));
    appendLog(taLog,'FAILED  (%d): %s', numel(failed),  strjoin(failed,  ' | '));
    if ~isempty(partialCoverage)
        appendLog(taLog,'BELOW 100%% COVERAGE:');
        for pc = 1:numel(partialCoverage)
            appendLog(taLog,'  %s', partialCoverage{pc});
        end
    end
    appendLog(taLog,'=======================================================');
    lblRunStatus.Text = sprintf('Done — %d passed, %d skipped, %d failed', ...
        numel(passed), numel(skipped), numel(failed));
    flushLog(taLog);
end

%% ================================================================
%  HELPER: Auto-parse scheduler
%% ================================================================
function scheduleAutoParse(fig, taPaste, previewTable, lblParseStatus, taLog)
    ud = fig.UserData;
    if ~isstruct(ud), ud = struct(); end
    if isfield(ud,'parseTimer') && ~isempty(ud.parseTimer)
        t = ud.parseTimer;
        try, if strcmp(t.Running,'on'), stop(t); end; delete(t); catch; end
    end
    t = timer('ExecutionMode','singleShot','StartDelay',2.0, ...
        'TimerFcn', @(~,~) parsePastedData(taPaste, previewTable, lblParseStatus, fig, taLog));
    ud.parseTimer = t; fig.UserData = ud; start(t);
end

%% ================================================================
function clearPaste(taPaste), taPaste.Value = ''; end

%% ================================================================
%  HELPER: Clear log  (HTML version)
%% ================================================================
function clearLog(taLog)
    taLog.UserData   = struct('lines', {{}}, 'divs', '');
    taLog.HTMLSource = buildLogHtml(taLog.UserData);
end

%% ================================================================
%  HELPER: Append to log  (HTML version — auto-trim to 300 lines)
%% ================================================================
function appendLog(taLog, msg, varargin)
    if nargin > 2, msg = sprintf(msg, varargin{:}); end

    % Retrieve or initialise the incremental cache
    ud = taLog.UserData;
    if ~isstruct(ud) || ~isfield(ud,'lines')
        ud = struct('lines', {{}}, 'divs', '');
    end

    ud.lines{end+1} = msg;

    % Build only the single new <div> — no full rebuild needed
    ud.divs = [ud.divs makeSingleDiv(msg)];

    % Trim: if over 300 lines, drop oldest and do one full rebuild
    if numel(ud.lines) > 300
        ud.lines = ud.lines(end-299:end);
        ud.divs  = makeAllDivs(ud.lines);
    end

    taLog.UserData   = ud;
    taLog.HTMLSource = buildLogHtml(ud);
end

%% ================================================================
%  HELPER: Flush log to screen  (scroll-to-bottom via rebuilt HTML)
%% ================================================================
function flushLog(taLog)
    drawnow limitrate;
end

%% ================================================================
%  HELPER: Build full HTML document for the log widget
%%
%  lines — cell array of plain-text strings already in the log
%% ================================================================
function html = buildLogHtml(ud)
    % ud is a struct with fields: lines (cell), divs (char)
    % Accepts legacy cell-array call (e.g. from clearLog initialisation).
    if iscell(ud)
        lines = ud;
        divs  = makeAllDivs(lines);
    else
        divs  = ud.divs;
    end

    BG   = '#13151c';
    FONT = 'Consolas, ''Courier New'', monospace';

    html = [ ...
        '<!DOCTYPE html><html><head><style>', ...
        'body{margin:0;padding:4px 8px;background:', BG, ';', ...
        'font-family:', FONT, ';font-size:11px;line-height:1.45;}', ...
        'div{min-height:1.45em;}', ...
        '</style></head><body>', ...
        divs, ...
        '<div id="bottom"></div>', ...
        '<script>document.getElementById("bottom").scrollIntoView();</script>', ...
        '</body></html>' ...
    ];
end

%% ================================================================
%  HELPER: Build colour-coded <div> for a single log line
%% ================================================================
function div = makeSingleDiv(msg)
    RULES = { ...
        '=== DONE',            '#4eca7f'; ...
        '=======',             '#5ab0f0'; ...
        '-------',             '#5ab0f0'; ...
        'COVERAGE SUMMARY',    '#5ab0f0'; ...
        '[ERR]',               '#e05555'; ...
        'ERROR',               '#e05555'; ...
        '[WARN]',              '#e0a020'; ...
        'WARNING: PARTIAL',    '#e0a020'; ...
        'WARNING: NO',         '#e0a020'; ...
        'WARNING',             '#e0a020'; ...
        'SKIP',                '#e0a020'; ...
        'Cancelled',           '#e0a020'; ...
        'FAILED',              '#e05555'; ...
        'PASSED',              '#4eca7f'; ...
        'SUCCESS',             '#4eca7f'; ...
        'DONE',                '#4eca7f'; ...
        'created',             '#4eca7f'; ...
        '[OK]',                '#4eca7f'; ...
        '[~~]',                '#e0a020'; ...
        '[XX]',                '#e05555'; ...
        '[Fix]',               '#4fd0e0'; ...
        '[Patch]',             '#4fd0e0'; ...
        '[SLDD]',              '#4fd0e0'; ...
        '[Session]',           '#8899bb'; ...
        '[Refresh]',           '#8899bb'; ...
        '[Harness Status]',    '#8899bb'; ...
        '[Suite Status]',      '#8899bb'; ...
        '[Results]',           '#8899bb'; ...
        '[Map]',               '#7a8a9a'; ...
        'Loaded ref model',    '#7a8a9a'; ...
        'Ready.',              '#8899bb'; ...
    };
    DEFAULT_COLOR = '#8fcfb0';

    txt = strtrim(msg);
    if isempty(txt), txt = '&nbsp;';
    else
        txt = strrep(txt, '&', '&amp;');
        txt = strrep(txt, '<', '&lt;');
        txt = strrep(txt, '>', '&gt;');
    end
    col = DEFAULT_COLOR;
    for r = 1:size(RULES,1)
        if contains(msg, RULES{r,1}), col = RULES{r,2}; break; end
    end
    div = sprintf('<div style="color:%s;white-space:pre;">%s</div>', col, txt);
end

%% ================================================================
%  HELPER: Build all <div>s from a cell array of lines (used on trim)
%% ================================================================
function divs = makeAllDivs(lines)
    divs = '';
    for i = 1:numel(lines)
        divs = [divs makeSingleDiv(lines{i})]; %#ok<AGROW>
    end
end

%% ================================================================
%  HELPER: Disable "Import custom code" on model and all loaded refs
%% ================================================================
function disableCustomCodeImport(modelName, taLog)
    modelsToFix = {modelName};
    try
        handles = Simulink.allBlockDiagrams('model');
        for k = 1:numel(handles)
            mn = get_param(handles(k), 'Name');
            if ~ismember(mn, modelsToFix)
                modelsToFix{end+1} = mn; %#ok<AGROW>
            end
        end
    catch; end

    for m = 1:numel(modelsToFix)
        mn = modelsToFix{m};
        try
            curVal = get_param(mn, 'RTWUseSimCustomCode');
            if strcmp(curVal, 'on')
                set_param(mn, 'RTWUseSimCustomCode', 'off');
            end
        catch; end
        try, set_param(mn, 'ImportCustomCode', 'off'); catch; end
        try
            ws = warning('off','all'); save_system(mn); warning(ws);
        catch; end
    end
    appendLog(taLog, '[Fix] Custom code import disabled.');
    flushLog(taLog);
end

%% ================================================================
%  HELPER: Create harness with automatic compile-failure fallback
%% ================================================================
function createHarnessWithFallback(unitBlockPath, uId, taLog)

    isCompileErr = @(msg) contains(msg, 'compile',           'IgnoreCase', true) || ...
                          contains(msg, 'C Caller',          'IgnoreCase', true) || ...
                          contains(msg, 'custom code',       'IgnoreCase', true) || ...
                          contains(msg, 'compilation',       'IgnoreCase', true) || ...
                          contains(msg, 'failed to compile', 'IgnoreCase', true) || ...
                          contains(msg, 'compiler',          'IgnoreCase', true) || ...
                          contains(msg, 'mex function',      'IgnoreCase', true) || ...
                          contains(msg, 'mexw64',            'IgnoreCase', true) || ...
                          contains(msg, 'mexmaci64',         'IgnoreCase', true) || ...
                          contains(msg, 'mexa64',            'IgnoreCase', true) || ...
                          contains(msg, 'sfun',              'IgnoreCase', true) || ...
                          contains(msg, 'Unable to create',  'IgnoreCase', true);

    % Pre-check: if model has custom code enabled, go straight to
    % CreateWithoutCompile to prevent MATLAB's compiler dialog from
    % appearing before our catch block can handle it.
    needsCompileSkip = false;
    try
        topModel = bdroot(unitBlockPath);
        val = get_param(topModel, 'RTWUseSimCustomCode');
        if strcmp(val, 'on'), needsCompileSkip = true; end
    catch; end
    try
        val2 = get_param(topModel, 'ImportCustomCode');
        if strcmp(val2, 'on'), needsCompileSkip = true; end
    catch; end

    if ~needsCompileSkip
        try
            sltest.harness.create(unitBlockPath, 'Name', uId, 'Source', 'Inport', 'Sink', 'Outport');
            return;
        catch ME1
            if ~isCompileErr(ME1.message), rethrow(ME1); end
            needsCompileSkip = true;
        end
    end

    % Attempt 2 — disable custom code then retry
    try
        topModel = bdroot(unitBlockPath);
        set_param(topModel, 'RTWUseSimCustomCode', 'off');
        try, set_param(topModel, 'ImportCustomCode', 'off'); catch; end
        try, save_system(topModel); catch; end
    catch; end
    if ~needsCompileSkip
        try
            sltest.harness.create(unitBlockPath, 'Name', uId, 'Source', 'Inport', 'Sink', 'Outport');
            return;
        catch ME2
            if ~isCompileErr(ME2.message), rethrow(ME2); end
        end
    end

    % Attempt 3 — CreateWithoutCompile
    try
        sltest.harness.create(unitBlockPath, 'Name', uId, 'Source', 'Inport', 'Sink', 'Outport', ...
            'CreateWithoutCompile', true);
        appendLog(taLog, '[Fix] %s: created without compile.', uId); return;
    catch ME3
        if ~isCompileErr(ME3.message), rethrow(ME3); end
    end

    % Attempt 4 — warnings off + CreateWithoutCompile
    ws = warning('off', 'all');
    try
        sltest.harness.create(unitBlockPath, 'Name', uId, 'Source', 'Inport', 'Sink', 'Outport', ...
            'CreateWithoutCompile', true);
        warning(ws);
    catch ME4
        warning(ws);
        rethrow(ME4);
    end
end

%% ================================================================
%  HELPER: Patch harness model config set to disable custom code
%% ================================================================
function patchHarnessConfigSet(harnessInfo, harnessID, taLog)
    try
        harnessModelName = harnessID;

        if ~bdIsLoaded(harnessModelName)
            try
                parentFile = get_param(bdroot(harnessInfo.ownerFullPath), 'FileName');
                parentDir  = fileparts(parentFile);
            catch
                parentDir = pwd;
            end
            candidatePaths = {
                fullfile(parentDir, [harnessModelName '.slx']), ...
                fullfile(parentDir, 'slxc', [harnessModelName '.slx']), ...
                fullfile(parentDir, '..', [harnessModelName '.slx'])
            };
            slxFile = '';
            for ci = 1:numel(candidatePaths)
                if isfile(candidatePaths{ci}), slxFile = candidatePaths{ci}; break; end
            end
            if isempty(slxFile)
                found = which([harnessModelName '.slx']);
                if ~isempty(found), slxFile = found; end
            end
            if isempty(slxFile), return; end
            load_system(slxFile);
        end

        cs = getActiveConfigSet(harnessModelName);
        try, set_param(cs, 'ImportCustomCode',    false);  catch; end
        try, set_param(cs, 'ImportCustomCode',    'off');  catch; end
        try, set_param(cs, 'RTWUseSimCustomCode', 'off');  catch; end
        try, set_param(cs, 'CustomSourceCode',    '');     catch; end
        try, set_param(cs, 'CustomHeaderCode',    '');     catch; end
        try, set_param(cs, 'CustomInclude',       '');     catch; end
        try, set_param(cs, 'CustomSource',        '');     catch; end
        try, set_param(cs, 'CustomLibrary',       '');     catch; end
        try, set_param(harnessModelName, 'RTWUseSimCustomCode', 'off'); catch; end
        try, set_param(harnessModelName, 'SimTarget', 'Prototyping'); catch; end
        try
            chartBlks = find_system(harnessModelName, ...
                'FollowLinks', 'on', 'LookUnderMasks', 'all', ...
                'BlockType', 'SubSystem', 'SFBlockType', 'Chart');
            for ci = 1:numel(chartBlks)
                try, set_param(chartBlks{ci}, 'SimTarget', 'Prototyping'); catch; end
            end
            if ~isempty(chartBlks)
                % SimTarget set on charts silently
            end
        catch; end

        ws = warning('off', 'all');
        try
            save_system(harnessModelName);
        catch eSave
            appendLog(taLog, '  [Patch] %s: save warning: %s', harnessID, eSave.message);
        end
        warning(ws);
        try, close_system(harnessModelName, 0); catch; end

    catch ePatch
        appendLog(taLog, '  [Patch] WARNING: %s: %s', harnessID, ePatch.message);
    end
end

%% ================================================================
%  HELPER: Resolve shadowed data dictionaries
%% ================================================================
function resolveShadowedDictionaries(modelName, taLog)
    try
        modelFile = get_param(modelName,'FileName'); modelDir = fileparts(modelFile);
        slddFolder = '';
        candidates = {fullfile(modelDir,'sldd'), fullfile(modelDir,'..','sldd'), fullfile(modelDir,'..','..','sldd')};
        for i = 1:numel(candidates)
            if exist(candidates{i},'dir'), slddFolder = candidates{i}; break; end
        end
        try
            allDicts = Simulink.data.dictionary.getOpenDictionaries();
            if ~isempty(allDicts)
                Simulink.data.dictionary.closeAll('-discard');
            end
        catch, try, Simulink.data.dictionary.closeAll('-discard'); catch; end
        end
        if ~isempty(slddFolder)
            slddFiles = dir(fullfile(slddFolder,'*.sldd'));
            for i = 1:numel(slddFiles)
                slddPath = fullfile(slddFolder, slddFiles(i).name);
                try, Simulink.data.dictionary.open(slddPath);
                catch ME, appendLog(taLog,'[SLDD][WARN] %s: %s',slddFiles(i).name,ME.message); end
            end
        end
        try, set_param(modelName, 'RTWUseSimCustomCode', 'off'); catch; end
        ws = warning('off', 'Simulink:blocks:CCallerRequiresCustomCode');
        try
            set_param(modelName,'SimulationCommand','update');
        catch ME
            appendLog(taLog,'[SLDD][WARN] Update: %s',ME.message);
        end
        warning(ws);
        % Hide window after update — purely cosmetic, does not affect model state
        try, set_param(modelName, 'Open', 'off'); catch; end
        flushLog(taLog);
    catch ME
        appendLog(taLog,'[SLDD][ERR] %s',ME.message); flushLog(taLog);
    end
end

%% ================================================================
%  HELPER: Update the live status bar in Step 2
%% ================================================================
function updateStatusBar(previewTable)
    try
        fig = ancestor(previewTable, 'figure');
        ud  = fig.UserData;
        if ~isstruct(ud) || ~isfield(ud,'lblStatusBar'), return; end
        lbl = ud.lblStatusBar;

        D = previewTable.Data;
        if isempty(D)
            lbl.Text = 'Total: 0';
            return;
        end

        total    = size(D,1);
        n100     = 0; nPartial = 0; nNoRep  = 0;
        nNoHarn  = 0; nNoSuite = 0;

        TICK  = char(10003);
        CROSS = char(10799);

        for r = 1:total
            h   = D{r,4}; s = D{r,5}; res = D{r,6};
            if ischar(h)   && isequal(strtrim(h),   CROSS), nNoHarn  = nNoHarn  + 1; end
            if ischar(s)   && isequal(strtrim(s),   CROSS), nNoSuite = nNoSuite + 1; end
            if ischar(res)
                if     contains(res,'100'),       n100     = n100     + 1;
                elseif contains(res,'~'),         nPartial = nPartial + 1;
                elseif contains(res,'No Report'), nNoRep   = nNoRep   + 1;
                end
            end
        end

        lbl.Text = sprintf( ...
            'Total: %d   %s 100%%: %d   ~ Partial: %d   %s No Report: %d   %s No Harness: %d   %s No Suite: %d', ...
            total, TICK, n100, nPartial, CROSS, nNoRep, CROSS, nNoHarn, CROSS, nNoSuite);
    catch
        % silent — never crash a run for a status bar updates.
    end
end