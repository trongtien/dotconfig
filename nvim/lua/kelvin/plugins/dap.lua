-- Debug (nvim-dap + nvim-dap-ui). Adapter của từng ngôn ngữ đăng ký ở file riêng
-- (Java: nvim-jdtls tự đăng ký khi jdtls chạy, xem plugins/java.lua).
--   <F5>         bắt đầu / chạy tiếp (lần đầu sẽ hỏi chọn cấu hình, vd. main class)
--   <F10>        step over        <F11>  step into        <F12>  step out
--   <F8>         dừng debug       <F7>   bật/tắt giao diện debug
--   <leader>b    đặt/xoá breakpoint
--   <leader>B    breakpoint có điều kiện (vd. i == 10)
local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- Tự mở giao diện khi bắt đầu debug, tự đóng khi kết thúc
dap.listeners.after.event_initialized["kelvin_dapui"] = function() dapui.open() end
dap.listeners.before.event_terminated["kelvin_dapui"] = function() dapui.close() end
dap.listeners.before.event_exited["kelvin_dapui"] = function() dapui.close() end

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })
vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticOk", linehl = "Visual" })

local map = function(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { desc = "Debug: " .. desc }) end
map("<F5>", dap.continue, "bắt đầu / chạy tiếp")
map("<F10>", dap.step_over, "step over")
map("<F11>", dap.step_into, "step into")
map("<F12>", dap.step_out, "step out")
map("<F8>", dap.terminate, "dừng")
map("<F7>", dapui.toggle, "bật/tắt giao diện")
map("<leader>b", dap.toggle_breakpoint, "đặt/xoá breakpoint")
map("<leader>B", function()
    vim.ui.input({ prompt = "Điều kiện: " }, function(cond)
        if cond and cond ~= "" then dap.set_breakpoint(cond) end
    end)
end, "breakpoint có điều kiện")
