%%
%% File: spBeamer.cls
%%
%% Copyright (C) 2025-2026 Haixuan Lin <haixuan.lin2005@gmail.com>
%%
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesExplClass {spBeamer} {2026-12-31} {2.0.0}
  {Ready-to-write beamer class for talks and seminars}


%%% ------------------------------------------------------------------ %%%
%%% Messages
%%% ------------------------------------------------------------------ %%%

\msg_new:nnnn { spBeamer } { unknown-choice }
  { Unknown~value~'#2'~for~option~'#1'. }
  { Valid~values~are:~#3. }

\msg_new:nnn { spBeamer } { patch-failed }
  { Could~not~patch~the~command~'#1'. }

\msg_new:nnn { spBeamer } { maketitle-ignored }
  { The~title~page~is~typeset~automatically;~\token_to_str:N \maketitle \ ignored. }


%%% ------------------------------------------------------------------ %%%
%%% Class options
%%% ------------------------------------------------------------------ %%%

\tl_new:N   \l__spbeamer_title_tl
\tl_new:N   \l__spbeamer_subtitle_tl
\tl_new:N   \l__spbeamer_author_tl
\tl_new:N   \l__spbeamer_author_short_tl
\tl_new:N   \l__spbeamer_affiliation_tl
\tl_new:N   \l__spbeamer_affiliation_short_tl
\tl_new:N   \l__spbeamer_date_tl
\str_new:N  \l__spbeamer_lang_str
\str_new:N  \l__spbeamer_style_str
\str_new:N  \l__spbeamer_section_style_str
\str_new:N  \l__spbeamer_ref_str
\str_new:N  \l__spbeamer_bibstyle_str
\str_new:N  \l__spbeamer_mathfont_str
\bool_new:N \l__spbeamer_colorlinks_bool
\bool_new:N \l__spbeamer_nocite_bool

\DeclareKeys
  {
    % Document metadata
    title              .tl_set:N   = \l__spbeamer_title_tl ,
    title              .initial:n  = { Here~is~title } ,
    subtitle           .tl_set:N   = \l__spbeamer_subtitle_tl ,
    author             .tl_set:N   = \l__spbeamer_author_tl ,
    author             .initial:n  = { author } ,
    authorinshort      .tl_set:N   = \l__spbeamer_author_short_tl ,
    affiliation        .tl_set:N   = \l__spbeamer_affiliation_tl ,
    affiliation        .initial:n  = { affiliation } ,
    affiliationinshort .tl_set:N   = \l__spbeamer_affiliation_short_tl ,
    date               .tl_set:N   = \l__spbeamer_date_tl ,
    date               .initial:n  = { \today } ,
    % Appearance
    lang               .choices:nn =
      { en , cn }
      { \str_set_eq:NN \l__spbeamer_lang_str \l_keys_choice_str } ,
    lang / unknown     .code:n     =
      { \msg_error:nnnnn { spBeamer } { unknown-choice } { lang } {#1} { en,~cn } } ,
    lang               .initial:n  = en ,
    style              .choices:nn =
      { 0 , 1 , 2 , 3 , 4 , 5 }
      { \str_set_eq:NN \l__spbeamer_style_str \l_keys_choice_str } ,
    style / unknown    .code:n     =
      { \msg_error:nnnnn { spBeamer } { unknown-choice } { style } {#1} { 0,~...,~5 } } ,
    style              .initial:n  = 0 ,
    sectionpagestyle   .choices:nn =
      { 0 , 1 }
      { \str_set_eq:NN \l__spbeamer_section_style_str \l_keys_choice_str } ,
    sectionpagestyle / unknown .code:n =
      {
        \msg_error:nnnnn { spBeamer } { unknown-choice }
          { sectionpagestyle } {#1} { 0,~1 }
      } ,
    sectionpagestyle   .initial:n  = 0 ,
    mathfont           .str_set:N  = \l__spbeamer_mathfont_str ,
    mathfont           .initial:n  = undefined ,
    colorlinks         .bool_set:N = \l__spbeamer_colorlinks_bool ,
    colorlinks         .initial:n  = true ,
    % Bibliography
    ref                .str_set:N  = \l__spbeamer_ref_str ,
    ref                .initial:n  = ref ,
    bibstyle           .str_set:N  = \l__spbeamer_bibstyle_str ,
    bibstyle           .initial:n  = undefined ,
    nocite             .bool_set:N = \l__spbeamer_nocite_bool ,
    nocite             .initial:n  = true ,
  }
\ProcessKeyOptions

\prg_new_conditional:Npnn \__spbeamer_if_cn: { T , F , TF }
  {
    \str_if_eq:VnTF \l__spbeamer_lang_str { cn }
      { \prg_return_true: } { \prg_return_false: }
  }


%%% ------------------------------------------------------------------ %%%
%%% Base class
%%% ------------------------------------------------------------------ %%%

\LoadClass [ aspectratio = 43 ] { beamer }

\setlength \parskip { 15pt }

% Only report boxes that are visibly bad.
\int_set:Nn \tex_hbadness:D { 10000 }
\int_set:Nn \tex_vbadness:D { 10000 }
\dim_set:Nn \tex_hfuzz:D { 5pt }
\dim_set:Nn \tex_vfuzz:D { 5pt }


%%% ------------------------------------------------------------------ %%%
%%% Packages
%%% ------------------------------------------------------------------ %%%

% Mathematics, physics and chemistry
\PassOptionsToPackage { version = 4 } { mhchem }
\RequirePackage { amsmath , amssymb , amsthm , amsfonts , mathtools }
\RequirePackage { esint , yhmath , cancel , tensor , physics }
\RequirePackage { mhchem , chemfig }

% Colours, graphics and tables
\RequirePackage { xcolor , xkcdcolors , graphicx , pgfplots }
\RequirePackage { tabularx , float , cuted }
\RequirePackage { tikz , tikz-cd , circuitikz }
\RequirePackage { array , pdfpages , tcolorbox }

% Text utilities
\RequirePackage { lipsum , fancyvrb , refcount , multicol , etoolbox }
\RequirePackage { hyperref }

% Chinese typesetting
\__spbeamer_if_cn:T
  {
    \sys_if_engine_xetex:TF
      { \RequirePackage { xeCJK } }
      { \RequirePackage { ctex } }
  }

% TikZ reads its libraries with the current category codes.
\ExplSyntaxOff
\pgfplotsset{compat = 1.18}
\usetikzlibrary{
  arrows, arrows.meta, backgrounds, bending, calc, decorations.markings,
  patterns, positioning, shapes, shapes.geometric, tikzmark
}
\ExplSyntaxOn


%%% ------------------------------------------------------------------ %%%
%%% Fonts
%%% ------------------------------------------------------------------ %%%

% Some font packages insist on defining these commands themselves.
\cs_new_protected:Npn \__spbeamer_load_mathfont:nn #1#2
  {
    \clist_map_inline:nn {#1} { \cs_set_eq:NN ##1 \scan_stop: }
    \RequirePackage {#2}
  }

% The summation sign of newtxmath is replaced by the Computer Modern one.
\cs_new_protected:Npn \__spbeamer_restore_sum:
  {
    \DeclareSymbolFont { orilargesymbols } { OMX } { cmex } { m } { n }
    \DeclareMathSymbol { \orisum } { \mathop } { orilargesymbols } { "50 }
    \cs_set_eq:NN \sum \orisum
  }

\str_case:VnF \l__spbeamer_mathfont_str
  {
    { undefined } { }
    { palatino  }
      { \__spbeamer_load_mathfont:nn { \mathscr , \widering } { newpxmath } }
    { fourier   } { \__spbeamer_load_mathfont:nn { \widering } { fourier } }
    { fouriernc } { \__spbeamer_load_mathfont:nn { \widering } { fouriernc } }
    { times     }
      {
        \__spbeamer_load_mathfont:nn { \widering } { newtxmath }
        \__spbeamer_restore_sum:
      }
    { newtx     }
      { \__spbeamer_load_mathfont:nn { \widering } { newtxmath , newtxtext } }
    { euler     } { \__spbeamer_load_mathfont:nn { \widering } { eulerpx } }
    { arev      } { \__spbeamer_load_mathfont:nn { } { arev } }
    { design    } { \__spbeamer_load_mathfont:nn { } { mathdesign } }
    { cmbridge  } { \__spbeamer_load_mathfont:nn { } { cmbright } }
    { k         } { \__spbeamer_load_mathfont:nn { } { kmath } }
    { ptmx      }
      {
        \__spbeamer_load_mathfont:nn { } { mathptmx , bm }
        \cs_set_eq:NN \boldsymbol \bm
      }
  }
  {
    \msg_error:nneee { spBeamer } { unknown-choice }
      { mathfont } { \l__spbeamer_mathfont_str }
      {
        palatino,~fourier,~fouriernc,~times,~newtx,~euler,~arev,~
        design,~cmbridge,~k,~ptmx
      }
  }

% Switch to the main (Song) Chinese typeface.
\__spbeamer_if_cn:T
  { \NewDocumentCommand \song { } { \CJKfamily { \CJKrmdefault } } }


%%% ------------------------------------------------------------------ %%%
%%% Bibliography
%%% ------------------------------------------------------------------ %%%

\str_if_eq:VnT \l__spbeamer_bibstyle_str { undefined }
  {
    \str_set:Ne \l__spbeamer_bibstyle_str
      { \__spbeamer_if_cn:TF { gb7714-2015 } { ieee } }
  }

\RequirePackage { xurl }
\RequirePackage
  [ backend = biber , sorting = none , style = \l__spbeamer_bibstyle_str ]
  { biblatex }
\RequirePackage { bookmark }

% The extension of the database is optional.
\str_if_eq:eeF { \str_range:Nnn \l__spbeamer_ref_str { -4 } { -1 } } { .bib }
  { \str_put_right:Nn \l__spbeamer_ref_str { .bib } }
\exp_args:NV \addbibresource \l__spbeamer_ref_str

\ExplSyntaxOff
\DeclareFieldFormat{url}{\url{#1}}
\DeclareFieldFormat{doi}{%
  \ifhyperref
    {\href{https://doi.org/#1}{DOI: \nolinkurl{#1}}}%
    {DOI: \nolinkurl{#1}}%
}
\ExplSyntaxOn


%%% ------------------------------------------------------------------ %%%
%%% Colours
%%% ------------------------------------------------------------------ %%%

% Style 0: brown-black and orange-red
\definecolor { orange          } { HTML } { F28165 }
\definecolor { deepgray        } { HTML } { 303030 }
\definecolor { yellow          } { HTML } { F0BE52 }
\definecolor { lightorange     } { HTML } { F19E58 }

% Style 1: white and black
\definecolor { Black           } { HTML } { 000000 }
\definecolor { White           } { HTML } { FFFFFF }
\definecolor { Gray            } { HTML } { BEBEBE }
\definecolor { DarkGray        } { HTML } { 4D4D4D }

% Style 2: light grey and teal
\definecolor { SlateGray       } { HTML } { 3E4E56 }
\definecolor { ReflectiveWhite } { HTML } { F7F7F7 }
\definecolor { TealBlue        } { HTML } { 2B6777 }
\definecolor { SeafoamGreen    } { HTML } { 588A8A }

% Style 3: white and deep green
\definecolor { OliveGreen      } { HTML } { 556B2F }
\definecolor { FruitOrange     } { HTML } { E85D04 }
\definecolor { LightGreen      } { HTML } { 82C91E }

% Style 4: grey and gold
\definecolor { SoleGray        } { HTML } { 494949 }
\definecolor { EmphaGold       } { HTML } { E6B878 }
\definecolor { LightGold       } { HTML } { FEFCCD }
\definecolor { Bronze          } { HTML } { B87333 }

% Style 5: Catppuccin lavender
\definecolor { Lavender        } { HTML } { CBA6F7 }
\definecolor { DarkPurple      } { HTML } { 1E1E2E }
\definecolor { Iris            } { HTML } { B4BEFE }
\definecolor { SoftPurple      } { HTML } { F2CDFF }

% #1: structure  #2: background  #3: highlight  #4: accent  #5: text
\cs_new_protected:Npn \__spbeamer_set_palette:nnnnn #1#2#3#4#5
  {
    \colorlet { primary   } {#1}
    \colorlet { secondary } {#2}
    \colorlet { blue      } {#3}
    \colorlet { accent    } {#4}
    \setbeamercolor { normal~text } { bg = secondary , fg = #5 }
  }

\str_case:Vn \l__spbeamer_style_str
  {
    { 0 }
      { \__spbeamer_set_palette:nnnnn { orange } { deepgray } { yellow } { lightorange } { white } }
    { 1 }
      { \__spbeamer_set_palette:nnnnn { Black } { White } { Gray } { DarkGray } { black } }
    { 2 }
      { \__spbeamer_set_palette:nnnnn { SlateGray } { ReflectiveWhite } { TealBlue } { SeafoamGreen } { black } }
    { 3 }
      { \__spbeamer_set_palette:nnnnn { OliveGreen } { ReflectiveWhite } { FruitOrange } { LightGreen } { black } }
    { 4 }
      { \__spbeamer_set_palette:nnnnn { EmphaGold } { SoleGray } { LightGold } { Bronze } { white } }
    { 5 }
      { \__spbeamer_set_palette:nnnnn { Lavender } { DarkPurple } { Iris } { SoftPurple } { white } }
  }


%%% ------------------------------------------------------------------ %%%
%%% Themes and templates
%%% ------------------------------------------------------------------ %%%

\useoutertheme { infolines }
\useinnertheme { rectangles }
\usefonttheme { professionalfonts }
\usecolortheme [ named = primary ] { structure }
\usecolortheme { sidebartab }
\usecolortheme { orchid }
\usecolortheme { whale }

\setbeamercolor { alerted~text        } { fg = blue }
\setbeamercolor { block~title~alerted } { bg = alerted~text.fg!90!black }
\setbeamercolor { block~title~example } { bg = accent!60!black }
\setbeamercolor { background~canvas   } { bg = secondary }

\setbeamerfont { title            } { series = \bfseries }
\setbeamerfont { author           } { series = \bfseries }
\setbeamerfont { institute        } { shape  = \itshape }
\setbeamerfont { section~title    } { series = \mdseries }
\setbeamerfont { subsection~title } { series = \mdseries }

\setbeamercovered { dynamic }
\setbeamertemplate { blocks } [ rectangle ]
\setbeamertemplate { caption } [ numbered ]
\setbeamertemplate { frametitle~continuation } { }
\cs_set:Npn \thefootnote   { \arabic { footnote } }
\cs_set:Npn \thempfootnote { \arabic { mpfootnote } }

\setbeamertemplate { footline }
  {
    \leavevmode
    \hbox:n
      {
        \begin { beamercolorbox }
          [ wd = 0.5\paperwidth , ht = 2.25ex , dp = 1ex , center ]
          { author~in~head/foot }
          \usebeamerfont { author~in~head/foot }
          \insertshortauthor \nobreakspace \nobreakspace
          ( \textit { \insertshortinstitute } )
        \end { beamercolorbox }
        \begin { beamercolorbox }
          [ wd = 0.5\paperwidth , ht = 2.25ex , dp = 1ex , right ]
          { date~in~head/foot }
          \usebeamerfont { date~in~head/foot }
          \insertframenumber { } ~ / ~ \inserttotalframenumber \hspace* { 2ex }
        \end { beamercolorbox }
      }
    \skip_vertical:n { 0pt }
  }

\setbeamertemplate { navigation~symbols }
  {
    \insertslidenavigationsymbol
    \insertframenavigationsymbol
    \insertsubsectionnavigationsymbol
    \insertsectionnavigationsymbol
    \hyperlink { content } { \insertdocnavigationsymbol }
  }


%%% ------------------------------------------------------------------ %%%
%%% Section pages
%%% ------------------------------------------------------------------ %%%

\setbeamertemplate { section~page }
  {
    \begin { centering }
      \begin { beamercolorbox } [ sep = 27pt , center ] { part~title }
        \usebeamerfont { section~title } \insertsection \par
        \usebeamerfont { subsection~title } \insertsubsection \par
      \end { beamercolorbox }
    \end { centering }
  }

\AtBeginSection [ ] { \frame { \sectionpage } }

\str_case:Vn \l__spbeamer_section_style_str
  {
    % A separate page announces every subsection.
    { 0 }
      { \AtBeginSubsection [ ] { \frame { \subsectionpage } } }
    % The table of contents is repeated with the current position highlighted.
    { 1 }
      {
        \setbeamertemplate { section~in~toc~shaded } [ default ] [ 50 ]
        \setbeamertemplate { subsection~in~toc~shaded } [ default ] [ 30 ]
        \setbeamertemplate { subsubsection~in~toc~shaded } [ default ] [ 15 ]
        \AtBeginSubsection [ ]
          {
            \begin { frame } { \l__spbeamer_toc_name_tl }
              \begin { multicols } { 2 }
                \tableofcontents
                  [
                    sectionstyle       = show/shaded ,
                    subsectionstyle    = show/shaded/shaded ,
                    subsubsectionstyle = show/show/shaded/shaded
                  ]
              \end { multicols }
            \end { frame }
          }
      }
  }


%%% ------------------------------------------------------------------ %%%
%%% Hyperlinks and PDF metadata
%%% ------------------------------------------------------------------ %%%

% beamer itself derives the PDF title and author from \title and \author.
\hypersetup
  {
    breaklinks    = true ,
    pdfkeywords   = { spBeamer } ,
    bookmarksopen = true
  }

\bool_if:NTF \l__spbeamer_colorlinks_bool
  {
    \hypersetup
      {
        colorlinks = true ,
        linkcolor  = . ,
        citecolor  = accent ,
        urlcolor   = accent ,
        filecolor  = accent
      }
  }
  { \hypersetup { hidelinks } }


%%% ------------------------------------------------------------------ %%%
%%% Title page and table of contents
%%% ------------------------------------------------------------------ %%%

\tl_new:N \l__spbeamer_toc_name_tl
\tl_new:N \l__spbeamer_bib_name_tl
\__spbeamer_if_cn:TF
  {
    \tl_set:Nn \l__spbeamer_toc_name_tl { 目录 }
    \tl_set:Nn \l__spbeamer_bib_name_tl { 参考文献 }
    \tl_set:Nn \figurename { 图 }
    \tl_set:Nn \tablename  { 表 }
  }
  {
    \tl_set:Nn \l__spbeamer_toc_name_tl { Contents }
    \tl_set:Nn \l__spbeamer_bib_name_tl { References }
  }

% \title, \subtitle, \author, \institute and \date are the beamer commands;
% the class options merely provide their initial values.
\tl_if_empty:NT \l__spbeamer_author_short_tl
  { \tl_set_eq:NN \l__spbeamer_author_short_tl \l__spbeamer_author_tl }
\tl_if_empty:NT \l__spbeamer_affiliation_short_tl
  { \tl_set_eq:NN \l__spbeamer_affiliation_short_tl \l__spbeamer_affiliation_tl }

\cs_new_protected:Npn \__spbeamer_set_info:Nnn #1#2#3 { #1 [ {#2} ] {#3} }
\cs_generate_variant:Nn \__spbeamer_set_info:Nnn { NVV }

\exp_args:NV \title    \l__spbeamer_title_tl
\exp_args:NV \subtitle \l__spbeamer_subtitle_tl
\exp_args:NV \date     \l__spbeamer_date_tl
\__spbeamer_set_info:NVV \author
  \l__spbeamer_author_short_tl \l__spbeamer_author_tl
\__spbeamer_set_info:NVV \institute
  \l__spbeamer_affiliation_short_tl \l__spbeamer_affiliation_tl

% \affiliation is a synonym of \institute, shared by the classes of the bundle.
\NewCommandCopy \affiliation \institute

\hook_gput_code:nnn { begindocument / end } { . }
  {
    \frame { \titlepage }
    \begin { frame } [ label = content ] { \l__spbeamer_toc_name_tl }
      \hypertarget { toc } { }
      \begin { multicols } { 2 }
        \tableofcontents
      \end { multicols }
    \end { frame }
    \bookmark [ dest = toc , level = 2 ] { \l__spbeamer_toc_name_tl }
    \cs_gset_protected:Npn \maketitle
      { \msg_warning:nn { spBeamer } { maketitle-ignored } }
  }


%%% ------------------------------------------------------------------ %%%
%%% Closing frames
%%% ------------------------------------------------------------------ %%%

% Do not repeat the frame title when a frame is broken automatically.
\cs_new_protected:Npn \__spbeamer_gobble_in_autobreak:N #1
  {
    \patchcmd \beamer@continueautobreak {#1} { \beamer@gobbleoptional }
      { }
      { \msg_error:nnn { spBeamer } { patch-failed } { beamer@continueautobreak } }
  }
\__spbeamer_gobble_in_autobreak:N \frametitle
\__spbeamer_gobble_in_autobreak:N \framesubtitle

\hook_gput_code:nnn { enddocument } { . }
  {
    \begin { frame } [ allowframebreaks , plain ]
      \frametitle
        {
          \int_compare:nNnT { \insertcontinuationcount } = { 1 }
            { \l__spbeamer_bib_name_tl }
        }
      \bool_if:NT \l__spbeamer_nocite_bool { \nocite { * } }
      \printbibliography [ title = \l__spbeamer_bib_name_tl ]
    \end { frame }
    \begin { frame } [ plain ] { }
      \centering
      \Huge \bfseries
      \textcolor { primary } { The~End }
    \end { frame }
  }


%%% ------------------------------------------------------------------ %%%
%%% User commands
%%% ------------------------------------------------------------------ %%%

% \hlmath{<colour>}{<formula>} and \hltext{<colour>}{<text>}
\NewDocumentCommand \hlmath { m m }
  { \colorbox { #1!17!secondary } { $ \displaystyle #2 $ } }
\NewDocumentCommand \hltext { m +m }
  { \colorbox { #1!17!secondary } {#2} }

% \mathcalbf{<symbols>}: bold calligraphic letters
\NewDocumentCommand \mathcalbf { m } { \boldsymbol { \mathcal {#1} } }

% \mybox{<text>}: rounded box in the primary colour, as wide as its contents
\newtcbox { \mybox }
  {
    colback  = primary ,
    colframe = primary ,
    coltext  = white ,
    boxrule  = 0.5pt ,
    arc      = 4pt ,
    boxsep   = 0pt ,
    left     = 6pt ,
    right    = 6pt ,
    top      = 6pt ,
    bottom   = 6pt
  }

\endinput
