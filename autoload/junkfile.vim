let s:default_directory = ($XDG_CACHE_HOME != '' ?
      \   $XDG_CACHE_HOME .. '/junkfile' : '~/.cache/junkfile')->expand(1)
let g:junkfile#directory =
      \ g:->get('junkfile#directory', s:default_directory)
let g:junkfile#edit_command =
      \ g:->get('junkfile#edit_command', 'edit')

function junkfile#init(filename='') abort
  const filename = g:junkfile#directory .. '/%Y/%m/'->strftime() .. a:filename
  const junk_dir = filename->fnamemodify(':h')
  if !junk_dir->isdirectory()
    call mkdir(junk_dir, 'p')
  endif
endfunction

function junkfile#open(prefix, ...) range abort
  const use_range = a:lastline - a:firstline > 0
  let saved_lines = []

  if use_range
    let saved_lines = a:firstline->getline(a:lastline)
  endif

  const postfix = a:000->get(0, '')
  let postfix_candidate = ''
  if !use_range && postfix == ''
    let postfix_candidate = '%:e'->expand()
  endif

  const filename = postfix == ''
        \ ? input('Junk Code: ', a:prefix .. postfix_candidate)
        \ : a:prefix .. postfix

  if filename ==# ''
    " Canceled: the current buffer stays as it is.
    return
  endif

  call junkfile#_open(filename)

  if use_range
    " Above the text of the file.  A new file has an empty line: not after
    " them.
    const is_empty = '$'->line() == 1 && 1->getline() ==# ''
    call append(0, saved_lines)
    if is_empty
      silent call deletebufline('%', '$'->line())
    endif
    write
  endif
endfunction

function junkfile#open_immediately(filename) abort
  call junkfile#_open(a:filename)
endfunction

function junkfile#_filename(filename) abort
  return g:junkfile#directory .. '/%Y/%m/'->strftime() .. a:filename
endfunction

function junkfile#_open(filename) abort
  call junkfile#init()
  execute g:junkfile#edit_command
        \ a:filename->junkfile#_filename()->fnameescape()
endfunction
