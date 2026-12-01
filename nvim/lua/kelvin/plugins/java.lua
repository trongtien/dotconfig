-- Java + Spring Boot
--   jdtls (Eclipse JDT LS) chạy qua nvim-jdtls thay vì vim.lsp.enable("jdtls"): có thêm
--   organize imports, extract method/variable, chạy + debug test JUnit, debug main class,
--   mở được class trong thư viện (decompile). Lombok được nạp sẵn.
--   spring-boot.nvim: gợi ý/kiểm tra application.yml/.properties, @Value, bean...
--   (chỉ bật trong project có phụ thuộc Spring Boot).
--
-- Cần trên máy: JDK 21+ (jdtls chạy bằng JDK mới nhất >= 21 trong /usr/lib/jvm; project
-- vẫn build bằng JDK mặc định của `archlinux-java`, đổi bằng :JdtSetRuntime).
-- Mason tự cài: jdtls, java-debug-adapter, java-test, vscode-spring-boot-tools.
--
-- Phím (chỉ trong file .java):
--   <leader>co   organize imports (thêm import thiếu, xoá import thừa)
--   <leader>cv   extract variable         <leader>cc   extract constant
--   <leader>cm   extract method (chọn đoạn code ở visual mode)
--   <leader>tc   chạy test cả class       <leader>tm   chạy test method dưới con trỏ
--   <leader>tp   chọn test để chạy
--   (Test chạy qua nvim-dap: đặt breakpoint bằng <leader>b là debug được luôn)
-- Debug app: <F5> rồi chọn main class (xem plugins/dap.lua)
-- Lệnh: :SpringRun (chạy app trong terminal), :JdtCompile, :JdtUpdateConfig (sau khi sửa
--   pom.xml/build.gradle), :JdtRestart, :JdtWipeDataAndRestart (khi jdtls lỗi lạ)

local mason = vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
local packages = { "jdtls", "java-debug-adapter", "java-test", "vscode-spring-boot-tools" }

-- Tự cài gói Mason còn thiếu (bỏ qua khi chạy headless), giống plugins/format.lua
if #vim.api.nvim_list_uis() > 0 then
    local registry = require("mason-registry")
    registry.refresh(function()
        for _, name in ipairs(packages) do
            local ok, pkg = pcall(registry.get_package, name)
            if ok and not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
        end
    end)
end

-- Các JDK đã cài (/usr/lib/jvm/java-<N>-openjdk...), sắp theo version tăng dần
local function find_jdks()
    local jdks = {}
    local default = vim.uv.fs_realpath("/usr/lib/jvm/default")
    for name in vim.fs.dir("/usr/lib/jvm") do
        local version = tonumber(name:match("^java%-(%d+)%-"))
        local path = vim.fs.joinpath("/usr/lib/jvm", name)
        if version and vim.fn.executable(path .. "/bin/java") == 1 then
            table.insert(jdks, {
                version = version,
                path = path,
                default = vim.uv.fs_realpath(path) == default,
            })
        end
    end
    table.sort(jdks, function(a, b) return a.version < b.version end)
    return jdks
end

-- Thư mục gốc project: ưu tiên chỗ có mvnw/gradlew/settings.gradle; không có thì lấy
-- pom.xml/build.gradle ngoài cùng (project nhiều module); cuối cùng là .git
local build_files = { "pom.xml", "build.gradle", "build.gradle.kts" }
local function has_build_file(dir)
    for _, f in ipairs(build_files) do
        if vim.uv.fs_stat(vim.fs.joinpath(dir, f)) then return true end
    end
    return false
end

local function find_root(buf)
    local root = vim.fs.root(buf, { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" })
    if root then return root end
    root = vim.fs.root(buf, build_files)
    if root then
        local parent = vim.fs.dirname(root)
        while parent ~= root and has_build_file(parent) do
            root, parent = parent, vim.fs.dirname(parent)
        end
        return root
    end
    return vim.fs.root(buf, ".git")
end

local function glob(pattern) return vim.fn.glob(pattern, true, true) end

-- Jar mở rộng nạp vào jdtls: debug, test, Spring Boot
local function bundles()
    local list = glob(mason .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar")
    for _, jar in ipairs(glob(mason .. "/packages/java-test/extension/server/*.jar")) do
        local name = vim.fs.basename(jar)
        -- 2 jar này không phải plugin của jdtls, nạp vào sẽ lỗi
        if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
            table.insert(list, jar)
        end
    end
    local ok, spring = pcall(require, "spring_boot")
    if ok then vim.list_extend(list, spring.java_extensions()) end
    return list
end

local warned = {}
local function warn_once(key, msg)
    if warned[key] then return end
    warned[key] = true
    vim.notify(msg, vim.log.levels.WARN)
end

-- Spring Boot LS cũng cần JDK 21+, và phải setup trước khi jdtls nạp project
local spring_ready = false
local function setup_spring(java_home)
    if spring_ready then return end
    local spring = require("spring_boot")
    if not spring.get_ls_from_mason() then return end -- Mason chưa cài xong
    spring.setup({
        java_cmd = java_home .. "/bin/java",
        project_filter = require("spring_boot.util").has_spring_boot_dependency,
    })
    spring_ready = true
end

local function on_attach(_, buf)
    local jdtls = require("jdtls")
    local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "Java: " .. desc })
    end
    map("n", "<leader>co", jdtls.organize_imports, "organize imports")
    map("n", "<leader>cv", jdtls.extract_variable, "extract variable")
    map("x", "<leader>cv", function() jdtls.extract_variable({ visual = true }) end, "extract variable")
    map("n", "<leader>cc", jdtls.extract_constant, "extract constant")
    map("x", "<leader>cc", function() jdtls.extract_constant({ visual = true }) end, "extract constant")
    map("x", "<leader>cm", function() jdtls.extract_method({ visual = true }) end, "extract method")
    map("n", "<leader>tc", jdtls.test_class, "test class")
    map("n", "<leader>tm", jdtls.test_nearest_method, "test method")
    map("n", "<leader>tp", jdtls.pick_test, "chọn test")
end

local function start_jdtls(buf)
    -- jdtls chỉ làm việc với file thật trên đĩa (class decompile jdt:// do nvim-jdtls tự lo)
    if not vim.startswith(vim.uri_from_bufnr(buf), "file://") then return end

    local jdks = find_jdks()
    local server_jdk
    for _, jdk in ipairs(jdks) do
        if jdk.version >= 21 then server_jdk = jdk end
    end
    if not server_jdk then
        warn_once("jdk", "jdtls cần JDK 21+: sudo pacman -S jdk21-openjdk")
        return
    end

    local jdtls_bin = mason .. "/bin/jdtls"
    if vim.fn.executable(jdtls_bin) == 0 then
        warn_once("jdtls", "jdtls chưa cài xong (xem :Mason), mở lại file .java sau khi cài xong")
        return
    end

    setup_spring(server_jdk.path)

    local root = find_root(buf) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
    -- Mỗi project một thư mục dữ liệu riêng (index, cache build) để jdtls không lẫn project
    local data_dir = vim.fs.joinpath(
        vim.fn.stdpath("cache"),
        "jdtls",
        vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 8)
    )

    local runtimes = {}
    for _, jdk in ipairs(jdks) do
        table.insert(runtimes, {
            name = jdk.version == 8 and "JavaSE-1.8" or ("JavaSE-" .. jdk.version),
            path = jdk.path,
            default = jdk.default or nil,
        })
    end

    local extended = vim.deepcopy(require("jdtls").extendedClientCapabilities)
    extended.resolveAdditionalTextEditsSupport = true -- auto import khi chọn gợi ý

    require("jdtls").start_or_attach({
        cmd = {
            jdtls_bin,
            "--jvm-arg=-javaagent:" .. mason .. "/packages/jdtls/lombok.jar",
            "--jvm-arg=-Xmx2g",
            "-data",
            data_dir,
        },
        cmd_env = { JAVA_HOME = server_jdk.path }, -- jdtls chạy bằng JDK >= 21
        root_dir = root,
        capabilities = require("blink.cmp").get_lsp_capabilities(),
        init_options = { bundles = bundles(), extendedClientCapabilities = extended },
        on_attach = on_attach,
        settings = {
            java = {
                configuration = {
                    updateBuildConfiguration = "interactive", -- hỏi khi pom.xml/build.gradle đổi
                    runtimes = runtimes,
                },
                eclipse = { downloadSources = true },
                maven = { downloadSources = true },
                references = { includeDecompiledSources = true },
                contentProvider = { preferred = "fernflower" }, -- decompile class không có source
                signatureHelp = { enabled = true, description = { enabled = true } },
                inlayHints = { parameterNames = { enabled = "literals" } },
                format = { enabled = true }, -- format khi lưu dùng jdtls (conform lsp_format fallback)
                completion = {
                    favoriteStaticMembers = {
                        "org.junit.jupiter.api.Assertions.*",
                        "org.assertj.core.api.Assertions.*",
                        "org.mockito.Mockito.*",
                        "org.mockito.ArgumentMatchers.*",
                        "org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*",
                        "org.springframework.test.web.servlet.result.MockMvcResultMatchers.*",
                    },
                    -- không gợi ý import mấy package nội bộ này
                    filteredTypes = { "com.sun.*", "io.micrometer.shaded.*", "java.awt.*", "jdk.*", "sun.*" },
                    importOrder = { "java", "javax", "jakarta", "org", "com", "" },
                },
                sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
                codeGeneration = {
                    useBlocks = true,
                    toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
                },
            },
        },
    }, {
        dap = { hotcodereplace = "auto" }, -- debug: sửa code + lưu là áp dụng luôn (nếu được)
    }, { bufnr = buf })
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("KelvinJava", { clear = true }),
    pattern = "java",
    callback = function(args) start_jdtls(args.buf) end,
})

-- :SpringRun  chạy app Spring Boot trong terminal phía dưới (Ctrl-c để dừng, i để gõ)
-- Muốn debug thì dùng <F5> và chọn class có @SpringBootApplication.
vim.api.nvim_create_user_command("SpringRun", function()
    local root = find_root(0) or vim.fn.getcwd()
    local has = function(f) return vim.uv.fs_stat(vim.fs.joinpath(root, f)) ~= nil end
    local cmd
    if has("mvnw") then
        cmd = "./mvnw spring-boot:run"
    elseif has("gradlew") then
        cmd = "./gradlew bootRun"
    elseif has("pom.xml") then
        cmd = "mvn spring-boot:run"
    elseif has("build.gradle") or has("build.gradle.kts") then
        cmd = "gradle bootRun"
    else
        return vim.notify("Không tìm thấy pom.xml / build.gradle trong " .. root, vim.log.levels.ERROR)
    end
    vim.cmd("botright 15new")
    vim.fn.jobstart(cmd, { term = true, cwd = root })
end, { desc = "Chạy Spring Boot app (mvnw spring-boot:run / gradlew bootRun)" })
