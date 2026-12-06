setlocal textwidth=80
setlocal colorcolumn=81
setlocal shiftwidth=2
setlocal wrap

" Hanging indent for wrapped list items, for both = and gq.
" Treesitter's markdown indentexpr left-aligns them instead.
function! s:MarkdownIndent() abort
  if v:lnum <= 1 || getline(v:lnum - 1) =~# '^\s*$'
    return indent(v:lnum)
  endif

  " A line opening its own list item keeps the indent it has.
  if getline(v:lnum) =~# &formatlistpat
    return indent(v:lnum)
  endif

  let l:marker = matchstr(getline(v:lnum - 1), &formatlistpat)
  if l:marker !=# ''
    return strdisplaywidth(l:marker)
  endif

  return indent(v:lnum - 1)
endfunction

setlocal indentexpr=s:MarkdownIndent()
