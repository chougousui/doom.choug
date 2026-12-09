;;; custom/my-rest/funcs.el -*- lexical-binding: t; -*-

(defun hc-toggle-header ()
  "调用 `verb-toggle-show-headers'，显示或隐藏响应 Header buffer。"
  (interactive)
  (call-interactively #'verb-toggle-show-headers))

(defun verb-read-systemd-cerds (file)
  "用 systemd-creds 解密 FILE，返回去除首尾空白后的明文字符串。"
  (let ((expanded-file (expand-file-name file)))
    (unless (file-exists-p expanded-file)
      (user-error "Credential file not found: %s" expanded-file))
    (string-trim
     (shell-command-to-string
      (format "systemd-creds --user decrypt %s" (shell-quote-argument expanded-file))))))

;; hc-mode 派生自 org-mode,继承了 org 链路的补全后端,在请求文件里都是干扰:
;; pcomplete-completions-at-point 提供 #+keyword 补全, cape-elisp-block 只用于
;; elisp 代码块, yasnippet-capf 把 org snippet(name -> #+name: )当候选
(defun +my-rest-setup-completion-h ()
  (dolist (backend '(pcomplete-completions-at-point
                     yasnippet-capf
                     cape-elisp-block))
    (remove-hook 'completion-at-point-functions backend t))
  ;; yasnippet-capf 在 mode hook 结束后被 yas-global-mode 重新挂载,
  ;; remove-hook 拦不住,从源头禁用它在 hc buffer 内挂载
  (setq-local yas-dont-activate-functions t)
  ;; 词补全后端;
  ;; cape-dabbrev-buffer-function 默认只扫同 mode buffer,改成 doom-visible-buffers,
  ;; 扫描范围限定为显示在窗口中的 buffer,包含 json-mode 响应 buffer 等其他来源
  (setq-local cape-dabbrev-buffer-function #'doom-visible-buffers)
  ;; dabbrev-case-replace 默认会把候选改写成所打前缀的大小写(打 na 时 Name 变 name),
  ;; 置 nil 保留候选在 buffer 中的原始大小写
  (setq-local dabbrev-case-replace nil)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 10 t))
