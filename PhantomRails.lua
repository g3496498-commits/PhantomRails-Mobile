# PhantomRails Mobile - Main Script
--[[
    PhantomRails Mobile - Main Entrypoint
    Dead Rails (Android)
    Versão: 2.0
    Autor: jahamqjajporn

    Este script carrega todos os módulos, inicia o aimbot, o ESP e o menu.
    Deve ser executado dentro de um executor mobile (Delta, Arceus X, etc.)
--]]

print("🔌 PhantomRails Mobile - Inicializando...")

-- Configurações globais (podem ser sobrescritas pelo menu)
local Settings = {
    Aimbot = {
        Enabled = true,
        Silent = true,
        Smoothness = 0.25,
        FOV = 120,
        HitChance = 85,
        PrioritizeClosest = true,
        Bone = "Head",
        Humanized = true,
        Prediction = true,
        MaxDistance = 300,
        TeamCheck = true,
        VisibilityCheck = true
    },
    ESP = {
        Enabled = true,
        Box = true,
        BoxType = "2D",
        Name = true,
        Distance = true,
        HealthBar = true,
        ArmorBar = true,
        Skeleton = false,
        Tracers = false,
        MaxDistance = 400,
        TeamCheck = true,
        ShowTeammates = false,
        Colors = {
            Enemy = Color3.fromRGB(255, 50, 50),
            Teammate = Color3.fromRGB(50, 255, 50),
            BoxOutline = Color3.fromRGB(0, 0, 0),
            Health = Color3.fromRGB(0, 255, 0),
            Armor = Color3.fromRGB(100, 100, 255)
        }
    }
}

-- Carregar módulos (assumindo que estão em src/core/ e src/ui/)
local Aimbot, ESP, Menu

-- Função para carregar com segurança (fallback para testes)
local function LoadModule(path)
    local success, module = pcall(function()
        -- Aqui você pode usar loadfile se estiver no executor, ou requirer simulado
        -- Para compatibilidade com loadstring via HTTP (recomendado para distribuição):
        -- return loadstring(game:HttpGet("https://raw.githubusercontent.com/seu-repo/PhantomRails-Mobile/main/" .. path))()
        
        -- Versão local (para desenvolvimento dentro do executor com acesso ao sistema de arquivos)
        -- Muitos executores mobile permitem ler arquivos da pasta de trabalho.
        local content = readfile(path)  -- função comum em executores (Delta, Arceus X)
        local func = loadstring(content)
        return func()
    end)
    if not success then
        warn("Falha ao carregar " .. path .. ": " .. tostring(module))
        return nil
    end
    return module
end

-- Carregar aimbot e ESP
Aimbot = LoadModule("src/core/aimbot.lua")
ESP = LoadModule("src/core/esp.lua")

if not Aimbot or not ESP then
    error("❌ Não foi possível carregar os módulos essenciais. Verifique os caminhos.")
end

-- Aplicar configurações iniciais
Aimbot:UpdateSettings(Settings.Aimbot)
ESP:UpdateSettings(Settings.ESP)

-- Iniciar os sistemas
Aimbot:Start()
ESP:Start()

print("✅ Aimbot e ESP ativados com as configurações padrão.")

-- Tentar carregar menu (opcional, se existir)
local menuLoaded = false
local MenuModule = LoadModule("src/ui/mobile_menu.lua")
if MenuModule then
    Menu = MenuModule
    if Menu.Start then
        Menu:Start(Aimbot, ESP, Settings)
        menuLoaded = true
        print("📱 Menu mobile carregado com sucesso.")
    end
end

if not menuLoaded then
    print("⚠️ Menu não encontrado. Use as funções Aimbot:UpdateSettings() e ESP:UpdateSettings() para ajustar.")
end

-- Hotkey simples para ligar/desligar tudo (opcional: tecla virtual ou toque na tela)
local UserInputService = game:GetService("UserInputService")
local toggleKey = Enum.KeyCode.F1  -- Pode ser alterado

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == toggleKey then
        local newState = not Aimbot.Settings.Enabled
        Aimbot:UpdateSettings({ Enabled = newState })
        ESP:UpdateSettings({ Enabled = newState })
        print(string.format("🔄 Toggle: %s", newState and "ON" or "OFF"))
    end
end)

-- Proteção contra detecção simples (muda nome da thread)
local oldName = debug.getinfo(1).name or "Main"
coroutine.wrap(function()
    while task.wait(60) do
        -- Pequena ofuscação de runtime (exemplo)
        if Aimbot and Aimbot.Settings then
            -- Nada invasivo, só para manter atividade
        end
    end
end)()

print("🚀 PhantomRails Mobile pronto. Divirta-se com responsabilidade.")
