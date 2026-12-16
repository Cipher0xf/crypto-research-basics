% 教材笔记 · XeLaTeX / Tectonic。把 Basics/Templates 加入 TeX 搜索路径。
% 例如在 Windows PowerShell、章节源稿所在目录运行：
%   $env:TEXINPUTS = 'D:/Research/Basics/Templates;' + $env:TEXINPUTS
%   latexmk -xelatex -outdir=build '2 - Encryption.tex'
% 或 tectonic -Z search-path=D:/Research/Basics/Templates -o build '2 - Encryption.tex'
% 先创建临时目录 build，编译完成后仅将 PDF 复制到 Notes 对应路径。
%
% 最小示例（标题和简介使用纯文本，特殊字符按 LaTeX 规则转义）：
% \documentclass{notes}
% \NotesBook{Crypto} % Crypto、Lattice 或 ZKP
% \NotesChapter{2}{加密}{Encryption} % 附录使用 \NotesAppendix{A}{数论基础}{Basic number theory}
% \begin{document}
% \NotesContents
% \NotesSection{香农密码}{区分密钥、消息与密文的分布。}{2}{4}
% \NotesReading % 可选参数是行距，例如 \NotesReading[19]
% \NotesTopic{定义与性质}
% 正文。每节默认另起一页；紧接上节时用 \NotesSection*。
% \end{document}
% 目录、书签和总页数需要多轮编译。更改章节顺序后请编译到引用稳定。

\NeedsTeXFormat{LaTeX2e}[2020-10-01]
\ProvidesClass{notes}[2026/12/16 Shared cryptography study notes]
\LoadClass[UTF8,a4paper,zihao=-4,scheme=plain,fontset=fandol]{ctexart}
\RequirePackage[margin=19mm,top=72bp,bottom=70bp]{geometry}
\RequirePackage{amsmath,amssymb,amsthm,booktabs,tikz,lastpage}
\RequirePackage[unicode,hidelinks,bookmarksnumbered=false]{hyperref}

% Windows 上带空格的 \jobname 可能含有双引号。只在计算辅助文件校验和时去掉引号。
\ExplSyntaxOn
\cs_if_exist:NT \RerunFileCheck
  {
    \tl_new:N \l_notes_auxfile_tl
    \cs_new_eq:NN \notes_auxfile_check: \RerunFileCheck
    \cs_set_protected:Npn \RerunFileCheck #1
      {
        \tl_set:Nx \l_notes_auxfile_tl { #1 }
        \tl_remove_all:Nn \l_notes_auxfile_tl { " }
        \exp_args:NV \notes_auxfile_check: \l_notes_auxfile_tl
      }
  }
\ExplSyntaxOff

% 与 Crypto 样例一致的字体。Windows 上直接调用系统字库，其他环境回退到 Fandol。
\IfFontExistsTF{Microsoft YaHei}{%
  \setmainfont[Ligatures=NoCommon]{Cambria}
  \newfontfamily\notes@ui[BoldFont={Microsoft YaHei Bold}]{Microsoft YaHei}
  \setsansfont{Arial}
  \setCJKsansfont[BoldFont={Microsoft YaHei Bold}]{Microsoft YaHei}
  \IfFontExistsTF{NotoSerifSC-ExtraLight}{%
    \setCJKmainfont[UprightFeatures={FakeBold=.45},BoldFont={Microsoft YaHei Bold}]{NotoSerifSC-ExtraLight}
  }{\setCJKmainfont[BoldFont={Microsoft YaHei Bold}]{SimSun}}%
}{\let\notes@ui\sffamily
  \ClassWarning{notes}{Using fallback fonts; check line breaks before publishing}}
% 中西文交界留出小空隙，较密的行可以少量收紧。
\xeCJKsetup{CJKecglue={\hskip .18em plus .08em minus .12em},
  CJKglue={\hskip 0pt plus .075em minus .025em}}

% 三本书的正文、公式及评分图标共用原样例的色值。
\definecolor{NotesBody}{HTML}{172E42}
\definecolor{NotesMath}{HTML}{112F46}
\definecolor{NotesFire}{HTML}{E75C30}
\definecolor{NotesFireEdge}{HTML}{DA4E24}
\definecolor{NotesFlame}{HTML}{FFCA68}
\definecolor{NotesStar}{HTML}{EDAA1B}
\definecolor{NotesStarEdge}{HTML}{D29313}
\definecolor{NotesInactive}{HTML}{F4F6F7}
\definecolor{NotesInactiveEdge}{HTML}{C5CED5}
\definecolor{NotesFooter}{HTML}{5A6A77}

% 依次为深色标题、主题强调色、目录摘要、分隔线、目录底色。
% NotesTeal 是已有章节引用的强调色名称，具体颜色由教材决定。
\newcommand{\notes@palette}[5]{%
  \definecolor{NotesInk}{HTML}{#1}%
  \definecolor{NotesTeal}{HTML}{#2}%
  \definecolor{NotesMuted}{HTML}{#3}%
  \definecolor{NotesLine}{HTML}{#4}%
  \definecolor{NotesWash}{HTML}{#5}%
  \colorlet{NotesBoxFill}{NotesWash!75!white}%
  \colorlet{NotesBand}{NotesWash!44!white}%
  \colorlet{NotesTableHead}{NotesLine!53!white}}

\input{math-macros.tex}
\input{crypto-macros.tex}

\newcommand{\NotesBook}[1]{%
  \ifcsname notes@book@#1\endcsname
    \csname notes@book@#1\endcsname
  \else
    \ClassError{notes}{Unknown book: #1}{Use Crypto, Lattice or ZKP.}%
  \fi}
\def\notes@book@Crypto{%
  \notes@palette{163751}{08776E}{455F70}{CDDCE2}{EDF5F4}%
  \def\notes@book{A Graduate Course in Applied Cryptography}%
  \def\notes@series{应用密码学研读笔记}}
\def\notes@book@Lattice{%
  \notes@palette{15365C}{175FA9}{486588}{C4D8EE}{ECF4FD}%
  \def\notes@book{A Gentle Introduction to Lattice-Based Cryptography}%
  \def\notes@series{格密码学研读笔记}}
\def\notes@book@ZKP{%
  \notes@palette{213B64}{7040A0}{495F7F}{D2D9E9}{F3EFFA}%
  \def\notes@book{Proofs, Arguments, and Zero-Knowledge}%
  \def\notes@series{零知识证明研读笔记}}
\newcommand{\NotesChapter}[3]{%
  \def\notes@id{#1}\def\notes@zh{#2}\def\notes@en{#3}%
  \def\notes@kind{第 #1 章}\def\notes@short{\notes@track{1.2}{CHAPTER}\kern7.2bp\ifnum#1<10 0\kern1.2bp\fi#1}}
\newcommand{\NotesAppendix}[3]{%
  \NotesChapter{#1}{#2}{#3}%
  \def\notes@kind{附录 #1}\def\notes@short{\notes@track{1.2}{APPENDIX}\kern7.2bp #1}}
\newcommand{\notes@two}[1]{\ifnum#1<10 0\fi#1}

% 长标题按可用宽度收缩，避免页眉页脚相撞。
\newsavebox{\notes@measure}
\newcommand{\notes@fit}[2]{%
  \leavevmode
  \sbox{\notes@measure}{#2}%
  \ifdim\wd\notes@measure>#1\relax
    \resizebox{#1}{!}{\usebox{\notes@measure}}%
  \else\usebox{\notes@measure}\fi}

% 固定页眉页脚的基线，正文行距、公式和图表均不参与定位。
\pagestyle{empty}
\newcommand{\notes@size}[1]{\fontsize{#1bp}{#1bp}\selectfont}
\ExplSyntaxOn
\cs_new_protected:Npn \notes_track:nn #1#2
  { \tl_map_inline:nn {#2} { \hbox{##1}\kern #1bp } \kern -#1bp }
\cs_generate_variant:Nn \notes_track:nn { no }
\cs_new_eq:NN \notes@track \notes_track:nn
\cs_new_eq:NN \notes@trackno \notes_track:no
\ExplSyntaxOff
\newcommand{\notes@logo}{%
  \begin{tikzpicture}[x=1bp,y=1bp]
    \fill[NotesTeal] (0,0)--(3.4,10.5)--(8,10.5)--(4.6,0)--cycle;
    \fill[NotesInk] (7.4,0)--(10.8,10.5)--(15.4,10.5)--(12,0)--cycle;
  \end{tikzpicture}}
% xdvipdfmx 默认仅按文字计算链接边界；显式包含图形、列间空白和整行高度。
\newcommand{\notes@link}[4]{%
  \special{pdf:ann width #2 height #3 depth #4 <<
    /Type /Annot /Subtype /Link /Border [0 0 0] /H /I
    /A << /S /GoTo /D (#1) >> >>}}
\newcommand{\notes@back}{%
  \notes@link{notes.home}{66.7bp}{13.5bp}{6bp}%
  \hbox to 66.7bp{%
    \rule[-5.7bp]{0pt}{19.5bp}\hfill
    \raisebox{0bp}[0pt][0pt]{\begin{tikzpicture}[x=1bp,y=1bp]
      \draw[NotesTeal,line width=1.25bp,line cap=round,line join=round]
        (3.75,0)--(0,3.75)--(3.75,7.5) (0,3.75)--(9.5,3.75);
    \end{tikzpicture}}\kern5bp
    \notes@size{9.375}\notes@track{.375}{返回目录}}}
\newcommand{\notes@running}{%
  \begingroup
  \setlength{\unitlength}{1bp}%
  \normalfont\color{NotesInk}%
  \put(54,-51.75){\color{NotesLine}\rule{\textwidth}{.75bp}}%
  \put(52.3,-43.5){\notes@logo}%
  \put(71.1,-42){\sffamily\bfseries\notes@size{9}\notes@trackno{1.275}{\notes@series}}%
  \ifnum\value{page}=1
    \put(540.3,-41.25){\makebox[0pt][r]{\sffamily\bfseries\notes@size{8.625}%
      \color{NotesTeal}\notes@track{1.2}{STUDY}\kern5bp\notes@track{1.2}{NOTES}}}%
  \else
    \put(463,-42){\makebox[0pt][r]{\sffamily
      \raisebox{.75bp}{\bfseries\notes@size{8.625}\color{NotesTeal}\notes@short}%
      \kern12bp\notes@size{9}\color{NotesFooter}%
      \notes@fit{153bp}{\notes@trackno{.975}{\notes@zh}}}}%
    \put(474.75,-48){\color{NotesLine}\rule{.75bp}{19.5bp}}%
    \put(474.7,-42){\sffamily\bfseries\color{NotesTeal}\notes@back}%
  \fi
  \put(54,-790.5){\color{NotesLine}\rule{\textwidth}{.75bp}}%
  \put(54,-808.5){\itshape\notes@size{9.75}\color{NotesFooter}%
    \notes@fit{425bp}{\notes@book\kern10bp/\kern10bp\notes@id\space\notes@en}}%
  \put(541.3,-808.5){\makebox[0pt][r]{\sffamily
    {\bfseries\notes@size{11.25}\notes@two{\thepage}}%
    \notes@size{9.375}\color{NotesFooter}\kern10bp/\kern10bp%
    \notes@two{\getpagerefnumber{LastPage}}}}%
  \endgroup}
\AddToHook{shipout/foreground}{\notes@running}
\AtBeginDocument{%
  \@ifundefined{notes@book}{\ClassError{notes}{Missing \string\NotesBook}{Set the book in the preamble.}}{}%
  \@ifundefined{notes@id}{\ClassError{notes}{Missing chapter}{Set \string\NotesChapter\space or \string\NotesAppendix.}}{}%
  \hypersetup{pdftitle={\notes@id\space\notes@zh\space(\notes@en)},pdfsubject={\notes@book}}%
  \color{NotesBody}\let\notes@bodycolor\current@color}
\setlength{\parindent}{0pt}
\setlength{\parskip}{.38em plus .1em}
\setlength{\emergencystretch}{1em}
\raggedbottom
\ctexset{subsection={format=\large\sffamily\bfseries\color{NotesTeal},beforeskip=10pt,afterskip=4pt}}
\newtheoremstyle{study}{7pt}{7pt}{\normalfont}{}%
  {\sffamily\bfseries\color{NotesTeal}}{}{.6em}{}
\theoremstyle{study}
\newtheorem{definition}{定义}
\renewcommand{\thedefinition}{\notes@id.\arabic{definition}}
\newtheorem{theorem}[definition]{定理}
\newtheorem{lemma}[definition]{引理}
\newtheorem{corollary}[definition]{推论}
\newtheorem{example}[definition]{例}
\renewcommand{\proofname}{证明}
% 自动编号仅为笔记内部编号。引用教材编号时可用 \SourceResult{定理 2.1}{...}。
\newcommand{\SourceResult}[2]{\par\textsf{\bfseries\color{NotesTeal}#1}\enspace #2\par}

% 只替换普通正文中的公式颜色，保留图内的局部对比色。
\newcommand{\notes@mathcolor}{\ifx\current@color\notes@bodycolor\color{NotesMath}\fi}
\everymath\expandafter{\the\everymath\notes@mathcolor}
\everydisplay\expandafter{\the\everydisplay\notes@mathcolor}
% 调整行距时保留统一正文色。可选参数为目标基线间距（bp）。
\newcommand{\NotesReading}[1][20]{%
  \par\color{NotesBody}\linespread{1}\fontsize{12bp}{#1bp}\selectfont
  \setlength{\parskip}{6bp plus 1pt}%
  \setlength{\topsep}{4bp}\setlength{\partopsep}{0pt}%
  \setlength{\abovedisplayskip}{8pt plus 1pt minus 1pt}%
  \setlength{\belowdisplayskip}{7pt plus 1pt minus 1pt}%
  \setlength{\abovedisplayshortskip}{4pt}%
  \setlength{\belowdisplayshortskip}{4pt}}
\renewcommand{\labelitemi}{\textcolor{NotesTeal}{\textbullet}}
\renewcommand{\labelenumi}{\textcolor{NotesTeal}{\sffamily\bfseries\arabic{enumi}.}}
\newcommand{\NotesTopic}[1]{\par\addvspace{8bp}%
  {\sffamily\bfseries\fontsize{14bp}{20bp}\selectfont\color{NotesTeal}#1\par}\nopagebreak}
\newcommand{\NotesBox}[2]{%
  \par\smallskip\begingroup\setlength{\fboxsep}{9bp}%
  \noindent\hbox{\color{NotesTeal!76!white}\vrule width 2.25bp%
  \color{NotesBody}\colorbox{NotesBoxFill}{\parbox{\dimexpr\linewidth-2\fboxsep-2.25bp\relax}{%
    \color{NotesBody}\fontsize{11.1bp}{18.4bp}\selectfont
    \textsf{\bfseries\color{NotesTeal}#1}\enspace #2}}}%
  \par\endgroup\smallskip}

% 图题和分隔线统一排版。默认从上往下绘制，几何图可用 [1cm] 改为向上。
\newenvironment{NotesFigure}[3][-1cm]{%
  \par\addvspace{7pt}\begingroup\setlength{\parskip}{4pt}%
  {\color{NotesLine}\hrule}\smallskip
  {\small\sffamily\bfseries\colorbox{NotesTeal}{\color{white}\strut #2}\enspace #3\par}%
  \centering\medskip
  \begin{tikzpicture}[x=1cm,y=#1,font=\small,>=stealth]
}{\end{tikzpicture}\par\medskip{\color{NotesLine}\hrule}\endgroup}
\definecolor{NotesAmber}{HTML}{A45421}

% 表格末行由环境统一收尾，不加 \\ 或 \NotesRowRule。
% 表头浅底、隔行底纹。整行绘制底色，避免宽表格列间的白缝。
\newcommand{\notes@band}[1]{%
  \color{#1}\hrule height\dimexpr\ht\@arstrutbox+\dp\@arstrutbox\relax
  \vskip-\dimexpr\ht\@arstrutbox+\dp\@arstrutbox\relax}
\newcommand{\NotesStripe}{\noalign{\color{NotesLine}\hrule height .55bp\notes@band{NotesBand}}}
\newcommand{\NotesRowRule}{\noalign{\color{NotesLine}\hrule height .55bp}}
\NewDocumentEnvironment{NotesTable}{m +b}{%
  \let\notes@mathcolor\relax
  \par\addvspace{5bp}\begingroup\centering\fontsize{10.8bp}{15bp}\selectfont
  \renewcommand{\arraystretch}{1.52}\setlength{\tabcolsep}{4bp}%
  \begin{tabular*}{\linewidth}{@{\hspace{6bp}\extracolsep{\fill}}#1@{\hspace{6bp}}}%
  \noalign{\color{NotesInk!40!white}\hrule height .85bp\notes@band{NotesTableHead}}%
  #2\end{tabular*}\par
  {\color{NotesLine}\hrule height .55bp}\endgroup\addvspace{5bp}}{}

% 评分图标按样例的 24 单位矢量路径绘制。点亮的火焰带内焰，空位只有浅底和描边。
\def\notes@fire{(10.1,1) .. controls (13,6.8) and (4,9) .. (4,15)
  arc[start angle=180,end angle=0,radius=8]
  .. controls (20,11.667) and (18.7,8.833) .. (16.1,6.5)
  .. controls (16.433,8.9) and (15.9,10.467) .. (14.5,11.2)
  .. controls (15.567,6.533) and (14.1,3.133) .. cycle}
\def\notes@flame{(12.3,12) .. controls (12.9,16) and (8.7,15.6) .. (8.7,19.1)
  arc[start angle=180,end angle=0,radius=3.45]
  .. controls (15.733,16.5) and (14.633,14.133) .. cycle}
\def\notes@star{(12,1.65)--(15.25,8.23)--(22.5,9.29)--(17.25,14.41)--
  (18.49,21.65)--(12,18.24)--(5.51,21.65)--(6.75,14.41)--(1.5,9.29)--(8.75,8.23)--cycle}
\newcommand{\notes@rating}[2]{%
  \begin{tikzpicture}[x=.53125bp,y=-.53125bp,line join=round,baseline=-6.375bp]
    \path[use as bounding box] (0,0) rectangle (128,24);
    \foreach \i in {1,...,5}{%
      \begin{scope}[shift={({26*(\i-1)},0)}]
        \ifnum\i>#1\relax
          \filldraw[fill=NotesInactive,draw=NotesInactiveEdge,line width=.717bp] #2;
        \else
          \ifx#2\notes@fire
            \filldraw[fill=NotesFire,draw=NotesFireEdge,line width=.425bp] \notes@fire;
            \fill[NotesFlame] \notes@flame;
          \else
            \filldraw[fill=NotesStar,draw=NotesStarEdge,line width=.425bp] \notes@star;
          \fi
        \fi
      \end{scope}}%
  \end{tikzpicture}}
% 目录使用统一列宽；标题、简介、评分和页码组成一个整行链接。
\newdimen\notes@half
\newcommand{\notes@row}[6]{%
  \hbox{\notes@link{notes.#1}{\the\textwidth}{\the\notes@half}{\the\notes@half}%
    \raisebox{0pt}[\notes@half][\notes@half]{\hbox to \textwidth{%
      \put(6.6,5){\sffamily\bfseries\notes@size{11.625}\color{NotesTeal}\notes@two{#1}}%
      \put(30.85,5){\sffamily\notes@ui\bfseries\notes@size{12.9}\color{NotesInk}\notes@fit{264bp}{#2}}%
      \put(30.85,-13){\sffamily\notes@ui\notes@size{10.125}\color{NotesMuted}\notes@fit{264bp}{#3}}%
      \put(300.5,0){\notes@rating{#4}{\notes@fire}}%
      \put(381.3,0){\notes@rating{#5}{\notes@star}}%
      \put(473,-4){\makebox[0pt][c]{\bfseries\notes@size{11.625}\color{NotesTeal}\notes@two{#6}}}%
      \hfil}}}%
  {\color{NotesLine!78!white}\hrule height .75bp}}
% 在 .aux 中保存每节元数据，下一轮排版首页。页码在页面输出时展开。
\newcommand{\notes@rows}{}
\newcount\notes@count
\newcommand{\NotesRecord}[6]{%
  \global\advance\notes@count by 1
  \g@addto@macro\notes@rows{\notes@row{#1}{#2}{#3}{#4}{#5}{#6}}}
\newcounter{notesunit}
\newcommand{\notes@validate}[1]{%
  \ifnum#1<1 \ClassError{notes}{Rating below 1}{Use 1 to 5.}\fi
  \ifnum#1>5 \ClassError{notes}{Rating above 5}{Use 1 to 5.}\fi}
\NewDocumentCommand{\NotesSection}{s m m m m}{%
  \par
  \IfBooleanTF{#1}{%
    \ifdim\dimexpr\pagegoal-\pagetotal\relax<5\baselineskip\clearpage\else\medskip\fi
  }{\clearpage}%
  \notes@validate{#4}\notes@validate{#5}%
  \refstepcounter{notesunit}%
  \IfBooleanTF{#1}{\hypertarget{notes.\arabic{notesunit}}{}}%
    {\special{pdf:dest (notes.\arabic{notesunit}) [@thispage /Fit]}}%
  \addcontentsline{toc}{section}{#2}%
  \protected@write\@auxout{}{\string\NotesRecord{\arabic{notesunit}}{#2}{#3}{#4}{#5}{\thepage}}%

  \nointerlineskip
  \hbox to \linewidth{%
    \rule{0pt}{17.25bp}%
    \makebox[31bp][l]{\normalfont\bfseries\notes@size{17.25}\color{NotesTeal}\notes@two{\arabic{notesunit}}}%
    \sffamily\notes@ui\bfseries\notes@size{19.875}\color{NotesInk}%
    \notes@fit{\dimexpr\linewidth-31bp\relax}{#2}\hfil}%
  \nobreak\vskip 5bp\nobreak}
% 短章名中英文同列，长章名分两行。右边为各书插图留出约 100 bp。
\newcommand{\notes@title}{%
  \sbox{\notes@measure}{\sffamily\bfseries\notes@size{30.75}\notes@zh
    \kern14bp\normalfont\itshape\notes@size{17.625}\color{NotesMuted}\notes@en}%
  \ifdim\wd\notes@measure>376bp
    \put(54,-81){\sffamily\notes@ui\bfseries\notes@size{12}\color{NotesTeal}\notes@kind}%
    \put(54,-115){\sffamily\bfseries\notes@size{30.75}\notes@fit{376bp}{\notes@zh}}%
    \put(54,-141){\itshape\notes@size{17.625}\color{NotesMuted}\notes@fit{\textwidth}{\notes@en}}%
  \else
    \put(54,-87){\sffamily\notes@ui\bfseries\notes@size{12}\color{NotesTeal}\notes@kind}%
    \put(54,-123.75){\usebox{\notes@measure}}%
  \fi}
\newcommand{\notes@cover}{%
  \begingroup
  \normalfont\color{NotesInk}\setlength{\unitlength}{1bp}%
  \notes@title
  \put(54,-189.75){\color{NotesWash}\rule{\textwidth}{32.25bp}}%
  \put(54,-159){\color{NotesTeal}\rule{\textwidth}{1.5bp}}%
  \put(54,-189.75){\color{NotesTeal!28!white}\rule{\textwidth}{.75bp}}%
  \put(61.4,-179.25){\sffamily\bfseries\notes@size{12}\notes@track{1.05}{目录}}%
  \put(98,-177.75){\sffamily\notes@size{9}\color{NotesMuted}点击条目跳转}%
  \put(368.1,-177.75){\sffamily\bfseries\notes@size{10.125}学习难度}%
  \put(454.2,-177.75){\sffamily\bfseries\notes@size{10.125}重要度}%
  \put(513.6,-177.75){\sffamily\bfseries\notes@size{10.125}页码}%
  \ifnum\notes@count>0
    \notes@half=\dimexpr(558bp/\notes@count-.75bp)/2\relax
    \ifnum\notes@count>14
      \ClassWarning{notes}{Dense directory; check the first page}%
      \notes@half=18.5bp
      \put(54,-747.75){\resizebox*{\textwidth}{558bp}{\vbox{\offinterlineskip\notes@rows}}}%
    \else
      \put(54,-747.75){\vbox{\offinterlineskip\notes@rows}}%
    \fi
  \fi
  \put(54,-768.75){\sffamily\notes@size{9.375}\color{NotesMuted}%
    难度取决于先修知识和推导复杂度。重要度依据各节在公钥密码构造、密码协议设计与安全证明中的作用评估。}%
  \endgroup}
\newcommand{\NotesContents}{%
  \special{pdf:dest (notes.home) [@thispage /Fit]}%
  \pdfbookmark[1]{目录}{notes.index}%
  \AddToHookNext{shipout/foreground}{\notes@cover}%
  \null\clearpage}
\endinput
