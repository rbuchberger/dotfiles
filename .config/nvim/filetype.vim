augroup filetypedetect
  " Mail
  autocmd BufRead,BufNewFile *mutt-* setfiletype mail
  " Wiki. For now we'll assume all files opened in the qutebrowser editor are wiki files.
  autocmd BufRead,BufNewFile *qutebrowser-editor-* setfiletype mediawiki
  " Caddyfile
  autocmd BufRead,BufNewFile Caddyfile,*.caddyfile setfiletype caddy
  " Ansible
  autocmd BufRead,BufNewFile */playbooks/*.yml,*/playbooks/*.yaml setfiletype yaml.ansible
  autocmd BufRead,BufNewFile */roles/*/tasks/*.yml,*/roles/*/tasks/*.yaml setfiletype yaml.ansible
  autocmd BufRead,BufNewFile */roles/*/handlers/*.yml,*/roles/*/handlers/*.yaml setfiletype yaml.ansible
  autocmd BufRead,BufNewFile */group_vars/*.yml,*/group_vars/*.yaml,*/host_vars/*.yml,*/host_vars/*.yaml setfiletype yaml.ansible
  autocmd BufRead,BufNewFile site.yml,site.yaml,playbook*.yml,playbook*.yaml setfiletype yaml.ansible
augroup END
