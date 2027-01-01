using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;
using System.Diagnostics;
using System.Threading;
using System.Runtime.InteropServices;
using System.Windows.Interop;

class RedThread : Window {
    static readonly string home = AppDomain.CurrentDomain.BaseDirectory;
    static readonly string movie = Path.Combine(home,"intro.mp4");
    static bool test, activated, probe, autoSkip;
    const string target = @"shell:AppsFolder\OpenAI.Codex_2p2nqsd0c76g0!App";
    readonly MediaElement video = new MediaElement();
    readonly DispatcherTimer timer = new DispatcherTimer();
    readonly Stopwatch clock = new Stopwatch();
    bool ending = false;
    double endTick;
    static void Log(string txt) {
        if(test) File.AppendAllText(Path.Combine(home,"silk-check.txt"),txt+Environment.NewLine);
    }
    static void OpenApp(){
        if(activated) return;
        activated=true;
        Log("Launch " + target);
        if(probe)return;
        try {
            Process.Start(new ProcessStartInfo(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows),"explorer.exe"),target){UseShellExecute=true});
        }catch {
            Process.Start(new ProcessStartInfo("https://chatgpt.com/"){UseShellExecute=true});
        }
    }
    void Skip(){
        OpenApp();timer.Stop();Log("Skip "+video.Position.TotalSeconds);Close();
    }
    void End(){
        if(ending)return;
        OpenApp();ending=true;endTick=clock.Elapsed.TotalSeconds;
    }
    RedThread(){
        Title="少司缘·银丝花阙";WindowStyle=WindowStyle.None;ResizeMode=ResizeMode.NoResize;
        ShowInTaskbar=false;Topmost=true;Background=Brushes.Black;
        WindowStartupLocation=WindowStartupLocation.CenterScreen;
        Width=SystemParameters.PrimaryScreenWidth;Height=SystemParameters.PrimaryScreenHeight;
        if(probe){Width=480;Height=270;ShowActivated=false;Topmost=false;Opacity=0.01;}
        else {WindowState=WindowState.Maximized;Cursor=Cursors.None;}
        video.LoadedBehavior=MediaState.Manual;video.UnloadedBehavior=MediaState.Close;
        video.Stretch=Stretch.UniformToFill;
        if(Width/Height<1.2 || Width/Height>1.95) video.Stretch=Stretch.Uniform;
        video.Volume=probe?0:0.44;
        Content=video;
        MouseDown+=delegate{ Skip(); };
        PreviewKeyDown+=(s,e)=>{if(e.Key==Key.Escape||e.Key==Key.Space||e.Key==Key.Enter)Skip();};
        Closed+=delegate{timer.Stop();video.Close();};
        video.MediaFailed+=(s,e)=>{Log("Media failed "+e.ErrorException.Message);End();};
        video.MediaOpened+=delegate{Log("Playing "+video.NaturalVideoWidth+"x"+video.NaturalVideoHeight);};
        video.MediaEnded+=delegate{Log("Completed");End();};
        Loaded+=delegate{
            timer.Interval=TimeSpan.FromMilliseconds(16);
            bool running=Process.GetProcessesByName("ChatGPT").Length>0;
            bool noted=false;
            timer.Tick+=delegate {
                double pos=video.Position.TotalSeconds, t=clock.Elapsed.TotalSeconds;
                if(!ending){
                    if(autoSkip && pos>.55){ Skip();return; }
                    if(pos>(running?6.9:0.55)) OpenApp();
                    if(pos>7.3 && !noted){ Log("Reached "+pos);noted=true; }
                    if(pos>7.64 || t>13.8 || (t>5.4 && pos<0.01)) End();
                }
                if(ending){
                    double u=Math.Min(1,(t-endTick)/.36);
                    if(!probe)Opacity=1-u*u*(3-2*u);video.Volume=(probe?0:.44)*(1-u);
                    if(u>=1){Log("Closed "+pos);Close();}
                }
            };
            clock.Start();timer.Start();
            video.Source=new Uri(movie);video.Play();
        };
    }
    [STAThread]
    static void Main(string[] args){
        probe=Array.IndexOf(args,"--check")>=0;
        test=probe||Array.IndexOf(args,"--verify")>=0;
        autoSkip=probe&&Array.IndexOf(args,"--skip")>=0;
        bool first;
        using(var alone=new Mutex(true,"Local\\Shaosiyuan_Pearl_Launch",out first)){
            if(!first)return;
            if(!File.Exists(movie)){OpenApp();return;}
            try{new Application().Run(new RedThread());}
            catch(Exception e){Log(e.Message);OpenApp();}
        }
    }
}
