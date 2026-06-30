/*
  One-shot launcher for build_retro_terminal.jsx.

  Opens your .aep (optional), then runs the retro terminal scene builder.

  Windows (one command, from PowerShell):
    powershell -ExecutionPolicy Bypass -File run_retro_terminal.ps1

  Or manually:
    "C:\Program Files\Adobe\Adobe After Effects 2024\Support Files\AfterFX.exe" "C:\path\to\your.aep" -r "C:\path\to\run_retro_terminal.jsx"

  Inside AE:
    File > Scripts > Run Script File... > run_retro_terminal.jsx
    (open your project first if PROJECT_FILE_PATH below is empty)
*/

(function runRetroTerminalLauncher() {
    function scriptDir() {
        return new File($.fileName).parent.fsName;
    }

    // Full path to your .aep file, or "" to auto-pick the newest .aep in PROJECT_FOLDER_PATH.
    var PROJECT_FILE_PATH = "";
    var PROJECT_FOLDER_PATH = "D:/Aniventure/Project";

    function findProjectFile() {
        if (PROJECT_FILE_PATH) {
            var configured = new File(PROJECT_FILE_PATH);
            if (configured.exists) {
                return configured;
            }
            alert("PROJECT_FILE_PATH not found:\n" + PROJECT_FILE_PATH);
            return null;
        }

        var searchFolders = [
            PROJECT_FOLDER_PATH,
            scriptDir() + "/../phosphor-litany-workspace",
            scriptDir() + "/..",
            scriptDir()
        ];

        var newest = null;
        for (var f = 0; f < searchFolders.length; f++) {
            var folder = new Folder(searchFolders[f]);
            if (!folder.exists) {
                continue;
            }
            var files = folder.getFiles("*.aep");
            if (!files || !files.length) {
                continue;
            }
            for (var i = 0; i < files.length; i++) {
                if (!newest || files[i].modified > newest.modified) {
                    newest = files[i];
                }
            }
        }
        return newest;
    }

    function projectIsOpen() {
        try {
            return app.project && app.project.file;
        } catch (e) {
            return !!app.project;
        }
    }

    if (!projectIsOpen()) {
        var projectFile = findProjectFile();
        if (projectFile) {
            app.open(projectFile);
        }
    }

    if (!app.project) {
        alert(
            "No After Effects project is open.\n\n" +
            "Either:\n" +
            "  1) Set PROJECT_FILE_PATH at the top of run_retro_terminal.jsx, or\n" +
            "  2) Open your .aep, then run this launcher again."
        );
        return;
    }

    var builder = new File(scriptDir() + "/build_retro_terminal.jsx");
    if (!builder.exists) {
        alert("Missing build_retro_terminal.jsx in:\n" + scriptDir());
        return;
    }

    $.evalFile(builder);
})();
