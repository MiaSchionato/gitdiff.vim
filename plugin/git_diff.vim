" =============================================================================
"  git.vim
" =============================================================================
"  Minimal inline git diff toggle for Vim 9 (no splits, no dependencies).
"  Highlights added lines with DiffAdd + '+' sign and displays deleted lines
"  inline above via Vim 9 virtual text properties (DiffDelete).
"  When the working tree is clean, falls back to HEAD~..HEAD (last commit).
"
"  Command: :GitDiffToggle
"  Default mapping: <leader>gd  (disable with let g:git_diff_no_mappings = 1)

if exists('g:loaded_git_inline_diff')
  finish
endif
let g:loaded_git_inline_diff = 1

function! GitDiffToggle(...) abort
  let l:buf = bufnr('%')
  if get(b:, 'git_diff_on', 0)
    call sign_unplace('GitInlineDiff', { 'buffer': l:buf })
    if has('textprop') && !empty(prop_type_get('GitInlineDel'))
      call prop_remove({ 'type': 'GitInlineDel', 'bufnr': l:buf, 'all': 1 })
    endif
    let b:git_diff_on = 0
    echom 'Git diff deactivated'
    return
  endif

  let l:path = expand('%:p')
  if empty(l:path)
    return
  endif
  let l:dir = shellescape(fnamemodify(l:path, ':h'))
  let l:file = shellescape(fnamemodify(l:path, ':t'))

  let l:note = ''
  if a:0 >= 2 && !empty(a:1) && !empty(a:2)
    let l:out = systemlist('git -C ' . l:dir . ' diff -U0 --no-color ' . shellescape(a:1) . ' ' . shellescape(a:2) . ' -- ' . l:file)
  elseif a:0 >= 1 && !empty(a:1)
    let l:out = systemlist('git -C ' . l:dir . ' diff -U0 --no-color ' . shellescape(a:1) . ' -- ' . l:file)
  else
    let l:out = systemlist('git -C ' . l:dir . ' diff -U0 --no-color HEAD -- ' . l:file)
    if v:shell_error != 0
      echohl WarningMsg | echom 'Git diff: not a repository, or no commits yet' | echohl None
      return
    endif
    if empty(l:out)
      let l:out = systemlist('git -C ' . l:dir . ' diff -U0 --no-color HEAD~ HEAD -- ' . l:file)
      if v:shell_error != 0 || empty(l:out)
        echom 'Git diff: nothing to show'
        return
      endif
      let l:note = ' (HEAD~..HEAD)'
    endif
  endif

  if v:shell_error != 0
    echohl WarningMsg | echom 'Git diff failed' | echohl None
    return
  endif
  if empty(l:out)
    echom 'Git diff: nothing to show'
    return
  endif

  if empty(sign_getdefined('GitInlineAdd'))
    call sign_define('GitInlineAdd', { 'text': '+', 'texthl': 'DiffAdd', 'linehl': 'DiffAdd' })
  endif
  if has('textprop') && empty(prop_type_get('GitInlineDel'))
    call prop_type_add('GitInlineDel', { 'highlight': 'DiffDelete' })
  endif

  let l:cur = 0
  let l:last_line = line('$')
  for l:line in l:out
    let l:m = matchlist(l:line, '^@@.*+\(\d\+\)')
    if !empty(l:m)
      let l:cur = str2nr(l:m[1])
    elseif l:line[0] ==# '+' && l:line[:2] !=# '+++'
      if l:cur >= 1 && l:cur <= l:last_line
        call sign_place(0, 'GitInlineDiff', 'GitInlineAdd', l:buf, { 'lnum': l:cur, 'priority': 100 })
      endif
      let l:cur += 1
    elseif l:line[0] ==# '-' && l:line[:2] !=# '---'
      if has('textprop')
        let l:lnum = max([1, min([l:cur, l:last_line])])
        call prop_add(l:lnum, 0, {
              \ 'type': 'GitInlineDel',
              \ 'bufnr': l:buf,
              \ 'text': ' - ' . l:line[1:],
              \ 'text_align': 'above',
              \ })
      endif
    endif
  endfor

  let b:git_diff_on = 1
  echom 'Git diff activated' . l:note
endfunction

command! -bar -nargs=* GitDiffToggle call call('GitDiffToggle', [<f-args>])

if !get(g:, 'git_diff_no_mappings', 0)
  nnoremap <silent> <leader>gd :GitDiffToggle<CR>
endif
