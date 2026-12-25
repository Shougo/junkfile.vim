" For TestVimOpen: junkfile#open() with a range.  Failures go to
" $JUNKFILE_RESULT; it says "ok" without any.
set nocompatible hidden nomore noswapfile
let s:errors = []

function! s:check(name, got, want) abort
  if a:got !=# a:want
    call add(s:errors, printf('%s: got %s, want %s', a:name, string(a:got), string(a:want)))
  endif
endfunction

function! s:run() abort
  let file = tempname()
  call writefile(['a', 'b', 'c', 'd'], file)
  execute 'edit' file
  let bufnr = bufnr('%')

  2,3call junkfile#open('new', '.txt')
  call s:check('new file', readfile(expand('%:p')), ['b', 'c'])
  call s:check('its name', expand('%:t'), 'new.txt')

  execute 'buffer' bufnr
  3,4call junkfile#open('new', '.txt')
  call s:check('existing file', readfile(expand('%:p')), ['c', 'd', 'b', 'c'])

  " Canceled: the buffer and its file stay.
  execute 'buffer' bufnr
  call feedkeys("\<C-u>\<CR>", 't')
  2,3call junkfile#open('')
  call s:check('canceled', [bufnr('%'), getline(1, '$'), readfile(file)],
        \ [bufnr, ['a', 'b', 'c', 'd'], ['a', 'b', 'c', 'd']])
endfunction

try
  let g:junkfile#directory = tempname()
  execute 'set runtimepath^=' . fnameescape($JUNKFILE_ROOT)
  call s:run()
catch
  call add(s:errors, v:throwpoint . ': ' . v:exception)
endtry
call writefile(empty(s:errors) ? ['ok'] : s:errors, $JUNKFILE_RESULT)
qall!
