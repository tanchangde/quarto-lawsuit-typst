#show: doc => lawsuit(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  author: ($for(author)$"$author$"$sep$, $endfor$),
$endif$
$if(papersize)$
  paper: "$papersize$",
$endif$
$if(margin)$
  margin: ($for(margin/pairs)$$it.key$: $it.value$,$endfor$),
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$endif$
$if(leading)$
  leading: $leading$,
$endif$
$if(par-spacing)$
  par-spacing: $par-spacing$,
$endif$
$if(first-line-indent)$
  first-line-indent: $first-line-indent$,
$endif$
$if(hide-page-number)$
  page-number: false,
$endif$
$if(hide-heading-number)$
  number-headings: false,
$endif$
$if(mainfont)$
  mainfont: "$mainfont$",
$endif$
$if(titlefont)$
  titlefont: "$titlefont$",
$endif$
$if(strongfont)$
  strongfont: "$strongfont$",
$endif$
$if(emphfont)$
  emphfont: "$emphfont$",
$endif$
$if(footerfont)$
  footerfont: "$footerfont$",
$endif$
  doc,
)