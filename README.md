# DOTFILES

Ghostty, Alacritty, Neovim и tmux используют светлую палитру Iceberg.
fzf настроен на светлый фон, bat — на тему GitHub.

## vim

## zellij

Устанавливает Zellij и разворачивает конфигурацию с tmux-совместимыми
клавишами, светлой темой Iceberg Light и строкой состояния `zjstatus`.

tmux и Zellij могут быть установлены одновременно. По умолчанию Alacritty
запускает tmux; для запуска Zellij выберите его при применении shell-роли:

```shell
ansible-playbook -c local -i localhost, strap_configs.yaml -t zellij,shell -e terminal_multiplexer=zellij
```

## zsh
Настраивает zsh через zgen, и добавляет функционал расширяемого конфига.

Файлы `*.zsh` из директорий `.zsh/alias.d`, `.zsh/custom.d`, `.zsh/profile.d` и
`.zsh/zshrc.d` автоматически подгружаются при старте терминала.
Разделение сделано для возможности как-то группировать конфиги логически.

Пример использования

```shell
ansible-playbook -c local -i localhost, strap_configs.yaml -t zsh -e home=$HOME -e custom_items=avito --diff
```

### Фичи
#### k8s config fork
Позволяет форкать текущий конфиг для текущей сессии:

```shell
kcfork
```

Создаётся копия `~/.kube/config` во временной директории,
что позволяет переключать кластер только для этой сессии.

Из минусов, все изменения внесённые через `kubectl config *` будут забыты
при завершении сессии.

Так же есть следующие команды (в скобках алиасы):
- `kube_config_reset(kcreset)` удаление сессионного конфига, и переключение на стандартный,
- `kube_config_refresh(kcrefresh)` обновление сессионного конфига из стандартного,
- `kube_config_persist(kcpersist)` сохранение текущего сессионного конфига в стандартный,
