名称：**LocTrans**
用flutter 写一个本地模型的翻译小工具，支持跨平台。
UI现代且美观：
主要功能:
首页：
上面输入框，用户输入待翻译的文本，下面文本框展示翻译后的译文，可以复制。
中间左侧选择翻译目标语言。默认是英文翻译成中文，若用户输入的是中文，则自动翻译成英文。中间右侧为翻译按钮，点击开始翻译

次页：一个简易和AI对话的页面。

设置页：选择、下载、删除本地模型，可随时切换模型；皮肤（浅色 / 深色 / 跟随系统）也在这里切换。

本地模型加载依赖库参考：https://pub.dev/packages/llamadart
默认APP不带模型文件，引导用户点击跳转设置页下载，显示下载进度。
程序启动先不加载模型到内存。当用户开始点击翻译，再开始加载模型。
显卡显存不足时（如小显存的亮机卡）自动按可用显存适配，仍分配失败则回退 CPU 加载，不因显存报错而无法使用。
设置页可选择模型运行方式（自动 / GPU 加速 / 仅 CPU）：打开设置页时探测本机显卡（设备名、显存）并给出推荐方案，可一键采用；切换后释放已加载的模型，下次翻译或对话时按新方式加载。
模型清单要方便扩展：新增模型只需在模型目录里加一条（id、显示名、下载地址、文件大小、SHA-256），设置页、记忆选择、下载与切换逻辑自动生效。
当前可选模型：
- Qwen3.5-0.8B Q4_K_M（默认，约 508 MB）：
  https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf
- MiniCPM5-1B Q4_K_M（约 656 MB）：
  https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF/resolve/master/MiniCPM5-1B-Q4_K_M.gguf
- Qwen3.5-2B Q4_K_M（约 1.2 GB）：
  https://modelscope.cn/models/unsloth/Qwen3.5-2B-GGUF/resolve/master/Qwen3.5-2B-Q4_K_M.gguf
- Hy-MT3-1.8B Q4_K_M（约 1.3 GB，翻译专用）：
  https://modelscope.cn/models/Tencent-Hunyuan/Hy-MT3-1.8B-GGUF/resolve/master/Hy-MT3-1.8B-Q4_K_M.gguf
- MiniCPM5-2B Q4_K_M（约 1.5 GB）：
  https://modelscope.cn/models/OpenBMB/MiniCPM5-2B-gguf/resolve/master/MiniCPM5-2B-Q4_K_M.gguf
- Gemma 4 E2B Q4_K_M（约 2.9 GB）：
  https://modelscope.cn/models/unsloth/gemma-4-E2B-it-GGUF/resolve/master/gemma-4-E2B-it-Q4_K_M.gguf