;;; custom/my-rest/config.el -*- lexical-binding: t; -*-

(use-package! verb
  :demand t
  :config
  ;; 统一配置 Verb 的 JSON 响应模式、默认请求 Header 和空响应显示行为
  (setq verb-json-use-mode #'json-ts-mode
        verb-base-headers '(("Accept" . "application/json"))
        verb-auto-show-headers-buffer 'when-empty)

  (load! "funcs")
  (load! "history")
  (hc-history-init)

  (define-derived-mode hc-mode org-mode "HC"
    "使用 Org 和 Verb 编写及发送 HTTP 请求的 major mode"
    (verb-mode 1))
  (add-to-list 'auto-mode-alist
               '("\\.ehc\\'" . hc-mode))

  ;; C-t 仅在 hc-mode 中进入 Verb 命令 map
  (map! :map hc-mode-map
        :desc "Verb"
        "C-t" verb-command-map)

  ;; 进入 Verb 命令 map 后的分组快捷键
  (map! :map verb-command-map
        (:prefix ("r" . "request")
         :desc "Export request draft"
         "d" #'verb-export-request-on-point-verb
         :desc "Send request and retain focus"
         "r" #'verb-send-request-on-point-display
         :desc "Send request and focus response"
         "o" #'verb-send-request-on-point-other-window)
        (:prefix ("v" . "variables")
         :desc "List variables"
         "l" #'verb-show-vars
         :desc "Set variable"
         "s" #'verb-set-var
         :desc "Unset all variables"
         "u" #'verb-unset-vars))

  ;; 保留直接发送并聚焦 response 窗口的快捷键
  (map! :map verb-mode-map
        :desc "Send request and focus response"
        "C-c C-c" #'verb-send-request-on-point-other-window)

  (add-hook! 'hc-mode-hook #'+my-rest-setup-completion-h))
