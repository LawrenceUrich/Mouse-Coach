using System;
using System.Diagnostics;

class Program
{
    static void Main()
    {
        ProcessStartInfo startInfo = new ProcessStartInfo();
        startInfo.FileName = "powershell.exe";
        
        // MUDANÇA AQUI: Adicionei "mc\\" antes do nome do arquivo
        // Nota: Em C#, usamos duas barras "\\" para representar uma pasta
        startInfo.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"mc\\MouseCoach.ps1\"";
        
        startInfo.UseShellExecute = false;
        startInfo.CreateNoWindow = true; 
        
        try {
            Process.Start(startInfo);
        }
        catch (Exception) { }
    }
}