using System;
using System.IO;
using System.Diagnostics;
using System.Collections.Generic;
using System.Web.Script.Serialization;
using System.Windows.Forms;

internal static class Launcher
{
    [STAThread]
    private static int Main(string[] args)
    {
        try
        {
            var dir = AppDomain.CurrentDomain.BaseDirectory;
            var cfg = new JavaScriptSerializer().Deserialize<Dictionary<string, string>>(
                File.ReadAllText(Path.Combine(dir, "target.json")));
            string target = cfg["target"];
            if (target.StartsWith("shell:AppsFolder\\", StringComparison.Ordinal) && target.IndexOf('"') < 0)
                Process.Start(new ProcessStartInfo("explorer.exe", "\"" + target + "\"") { UseShellExecute = true });
            else if (Path.IsPathRooted(target) && File.Exists(target) && Path.GetExtension(target).Equals(".exe", StringComparison.OrdinalIgnoreCase))
                Process.Start(new ProcessStartInfo(target) { UseShellExecute = true });
            else throw new InvalidOperationException("Invalid ChatGPT target. Run the installer again with -GPTPath if needed.");
            var helperArgs = "--bound-session";
            if (Array.IndexOf(args, "--settings") >= 0) helperArgs += " --settings";
            Process.Start(new ProcessStartInfo(Path.Combine(dir, "GPTDragonStartup.exe"), helperArgs)
                { UseShellExecute = false, CreateNoWindow = true, WorkingDirectory = dir });
            return 0;
        }
        catch (Exception e)
        {
            MessageBox.Show(e.Message, "GPT Dragon Startup", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
