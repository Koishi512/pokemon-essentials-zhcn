# Pokémon Essentials

本仓库是Essentials v22的简体中文翻译版。且包含以下附加内容：

* 1.Maker Studio：可以替代RPG Maker XP的地图编辑器。仅安装了插件部分。本体部分的下载请转到：<https://makerstudio.toskan.es/> 。
* 2.Generation 9 Pack：补全原版Essentials缺少的宝可梦、道具素材。额外添加了部分传说阿尔宙斯、传说Z-A、宝可梦冠军的要素。
  * OPTIONAL文件夹包含的内容：
    * Champions Movepool: 基于Pokémon Champions中宝可梦可掌握的招式的pokemon.txt与pokemon_forms.txt。需要时，可替换PBS中对应内容。
    * Champions Updated Moves: 基于Pokémon Champions中招式数据的moves.txt。需要时，可替换PBS中对应内容。
    * Gen 9 Backsprites in Vanilla Style: 第九世代宝可梦的第四世代风格背面贴图，以及对应的pokemon_metrics.txt。需要时，可替换对应内容。暂不包含第6、7、8世代（可能会追加）。
    * PLA Splinter Moves: 传说阿尔宙斯中，部分招式会使对手陷入碎片状态。需要时，用splinter moves.txt中的内容替换PBS/moves.txt中的内容。
    * PLZA Dark Void: 传说Z-A中，暗黑洞是攻击招式，命中率变为100%。需要时，替换PBS/moves.txt中的内容。
* 3.Essentials V22 Gen 9 Move Animations Pack：补全原版Essentials缺少的招式动画素材。

你可以基于此仓库的分支来开发你的同人游戏。这样一来，当此仓库进行更新时，你的同人游戏也能立即同步。

## 使用方式

直接下载，按照通常的方式使用或更新。或克隆此仓库，以便随时用GitHub同步更新。

## 脚本

脚本不再保存在 Scripts.rxdata 文件中。它们已被提取到单独的文件中，并放置在 Data/Scripts/ 文件夹（及其子文件夹）内。这样更便于与他人协作，并跟踪更改。

脚本按字母数字顺序加载到游戏中，从顶层文件夹（Data/Scripts/）开始，并采用深度优先的遍历方式。也就是说，先加载某个文件夹中的所有脚本，然后依次检查其每个子文件夹（同样按字母数字顺序），以查找需要加载或检查的文件/文件夹。

### 提取和重新集成脚本

此仓库的主文件夹中包含两个脚本文件：

* scripts_extract.rb - 运行此脚本可将 Scripts.rxdata 中的所有脚本提取为单独的 .rb 文件（任何现有的单独 .rb 文件都将被删除）。
  * Scripts.rxdata 会被备份到 ScriptsBackup.rxdata，随后被替换为一个仅读取单独 .rb 文件且不执行其他操作的版本。
* scripts_combine.rb - 运行此脚本可将所有单独的 .rb 文件重新合并回 Scripts.rxdata 中。
  * 单独的 .rb 文件将保留在原位置，但不再执行任何操作。

运行这些脚本需要安装 Ruby。我们的计划是用更易于用户使用的工具来替代这些脚本。

## 仓库里没有的文件

.gitignore 文件列出了不会被纳入此仓库的文件。具体包括：

* Screenshots/文件夹及其所有内容。
* 主项目文件夹中的几个文件（errorlog.txt）。
* 各种Harness或编辑器等产生的临时文件。

## 计划

翻译包含文字的UI内容。

添加更多常用插件，尤其是面向简体中文开发者或玩家的插件。如拼音输入法、拼音排序。
