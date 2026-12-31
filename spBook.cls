%%
%% File: spBook.cls
%%
%% Copyright (C) 2025-2026 Haixuan Lin <haixuan.lin2005@gmail.com>
%%
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesExplClass {spBook} {2026-12-31} {2.0.0}
  {Ready-to-write book class for lecture notes and long documents}


%%% ------------------------------------------------------------------ %%%
%%% Messages
%%% ------------------------------------------------------------------ %%%

\msg_new:nnnn { spBook } { unknown-choice }
  { Unknown~value~'#2'~for~option~'#1'. }
  { Valid~values~are:~#3. }

\msg_new:nnnn { spBook } { coverpage-not-found }
  { Cover~page~'#1'~not~found. }
  { Give~the~name~of~an~existing~.pdf~or~.tex~file. }


%%% ------------------------------------------------------------------ %%%
%%% Class options
%%% ------------------------------------------------------------------ %%%

\tl_new:N   \l__spbook_title_tl
\tl_new:N   \l__spbook_author_tl
\tl_new:N   \l__spbook_date_tl
\str_new:N  \g__spbook_coverpage_str
\str_new:N  \l__spbook_lang_str
\str_new:N  \l__spbook_geometry_str
\str_new:N  \l__spbook_ref_str
\str_new:N  \l__spbook_bibstyle_str
\str_new:N  \l__spbook_mathfont_str
\bool_new:N \l__spbook_margin_bool
\bool_new:N \l__spbook_colorbox_bool
\bool_new:N \l__spbook_colorlinks_bool
\bool_new:N \l__spbook_nocite_bool

\DeclareKeys
  {
    % Document metadata
    title      .tl_set:N   = \l__spbook_title_tl ,
    title      .initial:n  = { Here~is~title } ,
    author     .tl_set:N   = \l__spbook_author_tl ,
    author     .initial:n  = { author } ,
    date       .tl_set:N   = \l__spbook_date_tl ,
    date       .initial:n  = { \today } ,
    coverpage  .str_gset:N = \g__spbook_coverpage_str ,
    % Layout
    lang       .choices:nn =
      { en , cn }
      { \str_set_eq:NN \l__spbook_lang_str \l_keys_choice_str } ,
    lang / unknown     .code:n =
      { \msg_error:nnnnn { spBook } { unknown-choice } { lang } {#1} { en,~cn } } ,
    lang       .initial:n  = en ,
    geometry   .choices:nn =
      { a4 , b5 }
      { \str_set_eq:NN \l__spbook_geometry_str \l_keys_choice_str } ,
    geometry / unknown .code:n =
      { \msg_error:nnnnn { spBook } { unknown-choice } { geometry } {#1} { a4,~b5 } } ,
    geometry   .initial:n  = a4 ,
    margin     .bool_set:N = \l__spbook_margin_bool ,
    margin     .initial:n  = false ,
    mathfont   .str_set:N  = \l__spbook_mathfont_str ,
    mathfont   .initial:n  = undefined ,
    colorbox   .bool_set:N = \l__spbook_colorbox_bool ,
    colorbox   .initial:n  = false ,
    colorlinks .bool_set:N = \l__spbook_colorlinks_bool ,
    colorlinks .initial:n  = true ,
    % Bibliography
    ref        .str_set:N  = \l__spbook_ref_str ,
    ref        .initial:n  = ref ,
    bibstyle   .str_set:N  = \l__spbook_bibstyle_str ,
    bibstyle   .initial:n  = undefined ,
    nocite     .bool_set:N = \l__spbook_nocite_bool ,
    nocite     .initial:n  = true ,
  }
\ProcessKeyOptions

\prg_new_conditional:Npnn \__spbook_if_cn: { T , F , TF }
  {
    \str_if_eq:VnTF \l__spbook_lang_str { cn }
      { \prg_return_true: } { \prg_return_false: }
  }


%%% ------------------------------------------------------------------ %%%
%%% Base class
%%% ------------------------------------------------------------------ %%%

\LoadClass [ a4paper ] { book }

\__spbook_if_cn:T
  {
    \RequirePackage { setspace }
    \onehalfspacing
  }


%%% ------------------------------------------------------------------ %%%
%%% Packages
%%% ------------------------------------------------------------------ %%%

% Mathematics, physics and chemistry
\PassOptionsToPackage { version = 4 } { mhchem }
\RequirePackage { amsmath , amssymb , amsfonts , ntheorem , mathrsfs }
\RequirePackage { esint , yhmath , cancel , tensor , physics }
\RequirePackage { mhchem , chemfig }

% Colours, graphics and tables
\PassOptionsToPackage { table } { xcolor }
\PassOptionsToPackage { most } { tcolorbox }
\RequirePackage { xcolor , xkcdcolors , graphicx , pgfplots }
\RequirePackage { tabularx , float , cuted }
\RequirePackage { tikz , tikz-cd , circuitikz }
\RequirePackage { array , pdfpages }

% Text utilities
\RequirePackage { lipsum , fancyvrb , tcolorbox , etoolbox }
\RequirePackage { indentfirst }
\RequirePackage [ iso , english ] { isodate }

% Chinese typesetting
\__spbook_if_cn:T
  {
    \sys_if_engine_xetex:TF
      { \RequirePackage { xeCJK } }
      { \RequirePackage { ctex } }
  }

% TikZ reads its libraries with the current category codes.
\ExplSyntaxOff
\pgfplotsset{compat = 1.18}
\usetikzlibrary{
  arrows, arrows.meta, backgrounds, bending, calc,
  decorations.markings, patterns, shapes, tikzmark
}
\ExplSyntaxOn


%%% ------------------------------------------------------------------ %%%
%%% Fonts
%%% ------------------------------------------------------------------ %%%

% Some font packages insist on defining these commands themselves.
\cs_new_protected:Npn \__spbook_load_mathfont:nn #1#2
  {
    \clist_map_inline:nn {#1} { \cs_set_eq:NN ##1 \scan_stop: }
    \RequirePackage {#2}
  }

\str_case:VnF \l__spbook_mathfont_str
  {
    { undefined } { }
    { palatino  }
      { \__spbook_load_mathfont:nn { \mathscr , \widering } { newpxmath } }
    { fourier   } { \__spbook_load_mathfont:nn { \widering } { fourier } }
    { fouriernc } { \__spbook_load_mathfont:nn { \widering } { fouriernc } }
    { times     } { \__spbook_load_mathfont:nn { \widering } { newtxmath } }
    { newtx     }
      { \__spbook_load_mathfont:nn { \widering } { newtxmath , newtxtext } }
    { euler     }
      { \__spbook_load_mathfont:nn { \mathscr , \widering } { eulerpx } }
    { arev      } { \__spbook_load_mathfont:nn { } { arev } }
    { design    } { \__spbook_load_mathfont:nn { } { mathdesign } }
    { cmbridge  } { \__spbook_load_mathfont:nn { } { cmbright } }
    { k         } { \__spbook_load_mathfont:nn { } { kmath } }
    { ptmx      } { \__spbook_load_mathfont:nn { } { mathptmx } }
  }
  {
    \msg_error:nneee { spBook } { unknown-choice }
      { mathfont } { \l__spbook_mathfont_str }
      {
        palatino,~fourier,~fouriernc,~times,~newtx,~euler,~arev,~
        design,~cmbridge,~k,~ptmx
      }
  }

% Switch to the main (Song) Chinese typeface.
\__spbook_if_cn:T
  { \NewDocumentCommand \song { } { \CJKfamily { \CJKrmdefault } } }


%%% ------------------------------------------------------------------ %%%
%%% Page layout
%%% ------------------------------------------------------------------ %%%

\bool_if:NT \l__spbook_margin_bool
  { \RequirePackage { marginnote , sidenotes } }
\RequirePackage { geometry }

\str_case:Vn \l__spbook_geometry_str
  {
    { a4 }
      {
        \bool_if:NTF \l__spbook_margin_bool
          {
            \geometry
              {
                paper          = a4paper , twoside ,
                inner          = 28mm ,
                outer          = 60mm ,
                top            = 25mm ,
                bottom         = 30mm ,
                marginparwidth = 40mm ,
                marginparsep   = 8mm ,
                headheight     = 5ex ,
                headsep        = 5ex
              }
          }
          {
            \geometry
              {
                paper      = a4paper , twoside ,
                inner      = 2.54cm ,
                outer      = 2.54cm ,
                top        = 3cm ,
                bottom     = 3cm ,
                headheight = 6ex ,
                headsep    = 6ex
              }
          }
      }
    { b5 }
      {
        \bool_if:NTF \l__spbook_margin_bool
          {
            \geometry
              {
                paper          = b5paper , twoside ,
                inner          = 22mm ,
                outer          = 50mm ,
                top            = 25mm ,
                bottom         = 27mm ,
                marginparwidth = 38mm ,
                marginparsep   = 7mm ,
                headheight     = 5ex ,
                headsep        = 4ex
              }
          }
          {
            \geometry
              {
                paper      = b5paper , twoside ,
                textwidth  = 132mm ,
                textheight = 198mm ,
                headheight = 5ex ,
                headsep    = 5ex
              }
          }
      }
  }

\RequirePackage { fancyhdr }
\fancyhead [ LO ] { \rightmark }
\fancyhead [ RO ] { }
\fancyhead [ LE ] { }
\fancyhead [ RE ] { \leftmark }
\fancypagestyle { plain }
  {
    \fancyhead { }
    \cs_set:Npn \headrulewidth { 0pt }
  }
\pagestyle { fancy }


%%% ------------------------------------------------------------------ %%%
%%% Localisation
%%% ------------------------------------------------------------------ %%%

\tl_new:N \l__spbook_index_name_tl
\__spbook_if_cn:TF
  { \tl_set:Nn \l__spbook_index_name_tl { 陈述索引 } }
  { \tl_set:Nn \l__spbook_index_name_tl { Statement~Index } }

\__spbook_if_cn:T
  {
    \hook_gput_code:nnn { begindocument } { . }
      {
        \tl_set:Nn \contentsname   { 目录 }
        \tl_set:Nn \listfigurename { 插图索引 }
        \tl_set:Nn \listtablename  { 表格索引 }
        \tl_set:Nn \figurename     { 图 }
        \tl_set:Nn \tablename      { 表 }
        \tl_set:Nn \chaptername    { 章节 }
        \tl_set:Nn \appendixname   { 附录 }
      }
  }

% Running heads: chapters are numbered in the main matter only.
\cs_new_protected:Npn \__spbook_chapter_mark:nn #1#2
  { \markboth { \legacy_if:nT { @mainmatter } {#1} #2 } { } }

\hook_gput_code:nnn { begindocument } { . }
  {
    \cs_set_protected:Npn \chaptermark #1
      {
        \__spbook_if_cn:TF
          { \__spbook_chapter_mark:nn { 第~\thechapter{}~章 \quad } {#1} }
          {
            \__spbook_chapter_mark:nn
              { \MakeUppercase { \@chapapp } \  \thechapter . ~ }
              { \MakeUppercase {#1} }
          }
      }
  }


%%% ------------------------------------------------------------------ %%%
%%% Statements (theorem-like environments)
%%% ------------------------------------------------------------------ %%%

% Each statement accepts two optional arguments,
%
%    \begin{theorem}[<name>][<index entry>]
%
% and named statements are listed in the statement index automatically. The
% index entry defaults to the name and follows the syntax of \index.

\RequirePackage [ xindy , splitindex ] { imakeidx }
\makeindex
\makeindex
  [
    name    = statement ,
    title   = { \l__spbook_index_name_tl } ,
    columns = 2 ,
    intoc   = true ,
    program = truexindy ,
    options = { -M~texindy~-I~xelatex~-C~utf8 }
  ]

\tl_new:N \l__spbook_index_entry_tl
\cs_new_protected:Npn \__spbook_write_index:n #1 { \index [ statement ] {#1} }
\cs_generate_variant:Nn \__spbook_write_index:n { V }

% #1: environment  #2: English heading  #3: Chinese heading
\cs_new_protected:Npn \__spbook_new_statement:nnn #1#2#3
  {
    \__spbook_if_cn:TF
      { \__spbook_newtheorem:nn {#1} {#3} }
      { \__spbook_newtheorem:nn {#1} {#2} }
    \__spbook_index_statement:n {#1}
  }

\cs_new_protected:Npn \__spbook_newtheorem:nn #1#2
  { \newtheorem {#1} {#2} [ section ] }

% Wrap the environment created by ntheorem to handle the index entry.
\cs_new_protected:Npn \__spbook_index_statement:n #1
  {
    \cs_new_eq:cc { __spbook_#1_begin: } {#1}
    \cs_new_eq:cc { __spbook_#1_end:   } { end #1 }
    \RenewDocumentEnvironment {#1} { o o }
      {
        \tl_clear:N \l__spbook_index_entry_tl
        \IfNoValueTF {##1}
          { \use:c { __spbook_#1_begin: } }
          {
            \IfNoValueTF {##2}
              { \tl_set:Nn \l__spbook_index_entry_tl {##1} }
              { \tl_set:Nn \l__spbook_index_entry_tl {##2} }
            \use:c { __spbook_#1_begin: } [ {##1} ]
          }
      }
      {
        \tl_if_blank:VF \l__spbook_index_entry_tl
          { \__spbook_write_index:V \l__spbook_index_entry_tl }
        \use:c { __spbook_#1_end: }
      }
  }

\theoremlisttype { all }
\theorembodyfont { \normalfont }
\__spbook_if_cn:F { \theoremheaderfont { \bfseries \sffamily } }

\__spbook_new_statement:nnn { theorem                } { Theorem                } { 定理 }
\__spbook_new_statement:nnn { corollary              } { Corollary              } { 推论 }
\__spbook_new_statement:nnn { lemma                  } { Lemma                  } { 引理 }
\__spbook_new_statement:nnn { proposition            } { Proposition            } { 命题 }
\__spbook_new_statement:nnn { definition             } { Definition             } { 定义 }
\__spbook_new_statement:nnn { definition-theorem     } { Definition-Theorem     } { 定义--定理 }
\__spbook_new_statement:nnn { definition-proposition } { Definition-Proposition } { 定义--命题 }
\__spbook_new_statement:nnn { assumption             } { Assumption             } { 假定 }
\__spbook_new_statement:nnn { hypothesis             } { Hypothesis             } { 假设 }
\__spbook_new_statement:nnn { postulate              } { Postulate              } { 原理 }
\__spbook_new_statement:nnn { axiom                  } { Axiom                  } { 公设 }
\__spbook_new_statement:nnn { conjecture             } { Conjecture             } { 猜想 }
\__spbook_new_statement:nnn { example                } { Example                } { 例 }
\__spbook_new_statement:nnn { remark                 } { Remark                 } { 注记 }
\__spbook_new_statement:nnn { convention             } { Convention             } { 约定 }
\__spbook_new_statement:nnn { exercise               } { Exercise               } { 练习 }

% Proofs are not numbered and end with an open box.
\theoremheaderfont { \sffamily \bfseries }
\theoremstyle { nonumberplain }
\theoremseparator { \enspace }
\__spbook_if_cn:TF
  { \newtheorem { proof } { 证明 } }
  { \newtheorem { proof } { Proof } }
\__spbook_index_statement:n { proof }

\cs_new_protected:Npn \__spbook_qed:
  {
    \mode_if_horizontal:T { \unskip }
    \penalty 9999 \hbox:n { }
    \nobreak \hfill \quad \hbox:n { $ \square $ }
  }
\AtEndEnvironment { proof } { \__spbook_qed: }

% Coloured statements
\bool_if:NT \l__spbook_colorbox_bool
  {
    \definecolor { tudelft-groen        } { RGB } { 108 , 194 ,  74 }
    \definecolor { tudelft-paars        } { RGB } { 111 ,  29 , 119 }
    \definecolor { tudelft-roze         } { RGB } { 239 ,  96 , 163 }
    \definecolor { tudelft-rood         } { RGB } { 224 ,  60 ,  49 }
    \definecolor { tudelft-donkerblauw  } { RGB } {  12 ,  35 ,  64 }
    \definecolor { tudelft-bosgroen     } { RGB } {   0 , 155 , 119 }
    \definecolor { tudelft-cyaan        } { RGB } {   0 , 166 , 214 }
    \definecolor { tudelft-wit          } { RGB } { 255 , 255 , 255 }
    \definecolor { tudelft-zwart        } { RGB } {   0 ,   0 ,   0 }
    \definecolor { tudelft-turkoois     } { RGB } {   0 , 184 , 200 }
    \definecolor { tudelft-koningsblauw } { RGB } {   0 , 118 , 194 }
    \definecolor { tudelft-bordeaux     } { RGB } { 165 ,   0 ,  52 }
    \definecolor { tudelft-oranje       } { RGB } { 237 , 104 ,  66 }
    \definecolor { tudelft-geel         } { RGB } { 255 , 184 ,  28 }
    \definecolor { tudelft-donkergrijs  } { RGB } {  92 ,  92 ,  92 }

    % #1: environment  #2: colour
    \cs_new_protected:Npn \__spbook_color_statement:nn #1#2
      {
        \tcolorboxenvironment {#1}
          {
            enhanced ,
            breakable ,
            sharp~corners ,
            frame~hidden ,
            boxrule         = 0sp ,
            colback         = #2!3!white ,
            borderline~west = { 2pt } { 0pt } {#2}
          }
      }

    \__spbook_color_statement:nn { definition             } { tudelft-groen }
    \__spbook_color_statement:nn { definition-theorem     } { tudelft-groen }
    \__spbook_color_statement:nn { definition-proposition } { tudelft-groen }
    \__spbook_color_statement:nn { theorem                } { tudelft-paars }
    \__spbook_color_statement:nn { corollary              } { tudelft-roze }
    \__spbook_color_statement:nn { lemma                  } { tudelft-rood }
    \__spbook_color_statement:nn { proposition            } { tudelft-donkerblauw }
    \__spbook_color_statement:nn { assumption             } { tudelft-donkergrijs }
    \__spbook_color_statement:nn { postulate              } { tudelft-oranje }
    \__spbook_color_statement:nn { axiom                  } { tudelft-bordeaux }
  }


%%% ------------------------------------------------------------------ %%%
%%% Hyperlinks and PDF metadata
%%% ------------------------------------------------------------------ %%%

\RequirePackage
  [
    pdfusetitle        = true ,
    pdfkeywords        = { spBook } ,
    pdfpagelabels      = true ,
    bookmarksnumbered  = true ,
    breaklinks         = true ,
    hyperindex         = true
  ]
  { hyperref }

\bool_if:NTF \l__spbook_colorlinks_bool
  {
    \hypersetup
      {
        colorlinks = true ,
        linkcolor  = blue ,
        citecolor  = blue ,
        urlcolor   = teal ,
        filecolor  = magenta
      }
  }
  { \hypersetup { hidelinks } }


%%% ------------------------------------------------------------------ %%%
%%% Bibliography
%%% ------------------------------------------------------------------ %%%

\str_if_eq:VnT \l__spbook_bibstyle_str { undefined }
  {
    \str_set:Ne \l__spbook_bibstyle_str
      { \__spbook_if_cn:TF { gb7714-2015 } { ieee } }
  }

\RequirePackage { xurl }
\RequirePackage
  [
    backend  = biber ,
    style    = \l__spbook_bibstyle_str ,
    hyperref = auto ,
    backref  = true
  ]
  { biblatex }

% The extension of the database is optional.
\str_if_eq:eeF { \str_range:Nnn \l__spbook_ref_str { -4 } { -1 } } { .bib }
  { \str_put_right:Nn \l__spbook_ref_str { .bib } }
\exp_args:NV \addbibresource \l__spbook_ref_str


%%% ------------------------------------------------------------------ %%%
%%% Front matter
%%% ------------------------------------------------------------------ %%%

% \title, \author and \date are the kernel commands; the class options merely
% provide their initial values.
\exp_args:NV \title  \l__spbook_title_tl
\exp_args:NV \author \l__spbook_author_tl
\exp_args:NV \date   \l__spbook_date_tl

\NewDocumentCommand \coverpage { m }
  { \str_gset:Nn \g__spbook_coverpage_str {#1} }

% The extension of a .tex cover page is optional.
\cs_new_protected:Npn \__spbook_typeset_cover:n #1
  {
    \file_if_exist:nTF {#1}
      {
        \str_if_eq:eeTF
          { \exp_args:Ne \str_lowercase:n { \str_range:nnn {#1} { -4 } { -1 } } } { .pdf }
          { \includepdf {#1} }
          { \input {#1} }
      }
      { \msg_error:nnn { spBook } { coverpage-not-found } {#1} }
  }
\cs_generate_variant:Nn \__spbook_typeset_cover:n { V }

% \frontmatter also typesets the cover, the title page and the contents.
\hook_gput_code:nnn { cmd / frontmatter / after } { . }
  {
    \pagestyle { empty }
    \str_if_empty:NF \g__spbook_coverpage_str
      {
        \cs_gset:Npn \thepage { C \arabic { page } }
        \__spbook_typeset_cover:V \g__spbook_coverpage_str
        \pagestyle { empty }
      }

    \newgeometry
      { left = 0pt , right = 0pt , top = 0pt , bottom = 0pt , noheadfoot }
    \pagenumbering { roman }
    \maketitle
    \restoregeometry

    \pagestyle { fancy }
    \tableofcontents
    \setcounter { page } { 1 }
    \thispagestyle { empty }
    \addtocontents { toc } { \protect \thispagestyle { empty } }
    \cleardoublepage
    \setcounter { page } { 1 }
  }


%%% ------------------------------------------------------------------ %%%
%%% Appendix and back matter
%%% ------------------------------------------------------------------ %%%

\hook_gput_code:nnn { cmd / appendix / after } { . }
  {
    \__spbook_if_cn:T
      {
        \cs_set_protected:Npn \chaptermark #1
          { \__spbook_chapter_mark:nn { 附录~\thechapter{} \quad } {#1} }
      }
    \cs_set_protected:Npn \sectionmark #1
      { \markright { \S \thesection{} \quad #1 } }
  }

% The counters restart in every chapter, hence record their use on the way.
\bool_new:N \g__spbook_figure_bool
\bool_new:N \g__spbook_table_bool
\cs_new_protected:Npn \__spbook_record_floats:
  {
    \int_compare:nNnT { \value { figure } } > { 0 }
      { \bool_gset_true:N \g__spbook_figure_bool }
    \int_compare:nNnT { \value { table } } > { 0 }
      { \bool_gset_true:N \g__spbook_table_bool }
  }
\hook_gput_code:nnn { cmd / chapter / before } { . } { \__spbook_record_floats: }

% #1: command that typesets the list  #2: heading of the list
\cs_new_protected:Npn \__spbook_typeset_list:Nn #1#2
  {
    \cleardoublepage
    \phantomsection
    \addcontentsline { toc } { chapter } {#2}
    #1
  }

\hook_gput_code:nnn { enddocument } { . }
  {
    \__spbook_record_floats:
    \appendix
    \backmatter

    \bool_if:NT \g__spbook_figure_bool
      { \__spbook_typeset_list:Nn \listoffigures { \listfigurename } }
    \bool_if:NT \g__spbook_table_bool
      { \__spbook_typeset_list:Nn \listoftables { \listtablename } }
    \printindex [ statement ]

    \bool_if:NT \l__spbook_nocite_bool { \nocite { * } }
    \__spbook_if_cn:TF
      { \printbibliography [ heading = bibintoc , title = 参考文献 ] }
      { \printbibliography [ heading = bibintoc ] }
  }

\endinput
