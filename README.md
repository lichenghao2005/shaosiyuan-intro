# 少司缘 · 银丝花阙

珠光版启动动画，8 秒，2560 × 1440，60 帧/秒。直接播放 [intro.mp4](intro.mp4) 即可预览。银丝描出人物轮廓，红绸掠过时切换姿态，珠链随动作摆动。

## Windows 启动器

在安装了 .NET Framework 4.x 和 ChatGPT 桌面应用的 Windows 上，从仓库根目录运行以下 PowerShell 命令。

```powershell
.\build.ps1
.\SilkLaunch.exe
```

将生成的启动器和 intro.mp4 放在同一目录。启动器播放动画并打开桌面应用，单击鼠标、按 Esc、空格或回车可跳过。启动器使用 SilkLaunch.cs 中的应用标识。不同安装渠道可能需要更换该标识。构建不会更改系统快捷方式。

## 重新渲染

需要 Python、OpenGL 3.3 和带 libx264 的 FFmpeg。将 ffmpeg 加入 PATH，或将环境变量 FFMPEG 设为可执行文件的完整路径。

```powershell
python -m pip install -r requirements.txt
python render/pearl.py check
python render/pearl.py test
python render/pearl.py
```

check 检查转场遮挡，test 输出预览图集。最后一条命令生成无声视频 render/pearl-raw.mp4。要沿用原片音轨，可在 FFmpeg 已加入 PATH 时运行以下命令。

```powershell
ffmpeg -i render/pearl-raw.mp4 -i intro.mp4 -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart preview.mp4
```

render 目录包含人物和背景贴图、GLSL 着色器及珠链模拟代码。角色使用分镜贴图，项目不包含游戏的原始三维模型。仅作个人项目存档。
