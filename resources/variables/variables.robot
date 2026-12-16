*** Settings ***
# E-mail e senha da conta de teste ficam fora do git (ver credenciais.example.robot)
Resource    credenciais.robot

*** Variables ***
${BROWSER}                   chrome
${URL}                    https://nicolasstudio.github.io/Eternal-Adventure/

${MODAL_LOGIN}            css:.login-panel

${LOADING_SCREEN}         css:#loading-screen .loading-screen

${LOGIN_INPUT}            css:.login-email

${PASSWORD_INPUT}         css:.login-password

${LOGIN_BUTTON}           id:login-submit

# Modal "Conta em uso" (botão Desconectar e continuar)
${SESSION_CONFLICT_CONFIRM}    css:.continue-modal .continue-yes-danger

# Variáveis para criar novo jogo
${NEW_GAME_BUTTON}        css:.btn-new-game

# Continuar: abre "Seus Personagens" (habilitado só se a conta tem personagem)
${CONTINUE_BUTTON}          id:btn-continue
${CHARACTER_SELECT_MODAL}    css:.character-select-modal

${OVERWRITE_YES_BUTTON}      id:home-confirm-yes

${MODAL_NEW_GAME}          css:.continue-modal

${CHARACTER_NAME_INPUT}    css:.continue-modal .name-entry-input

${CONFIRM_BUTTON}          css:.continue-modal .name-entry-confirm

${NAME_ENTRY_ERROR}        css:.continue-modal .name-entry-error

# Nome de personagem que já existe no jogo (caso de nome repetido)
${EXISTING_CHARACTER_NAME}    Teste937

# Tela de seleção de classe
${TITLE_SELECT_CLASS}        css:.class-selection__title

&{CLASS_CARDS}
...    warrior=css:.class-card[data-class="warrior"]
...    archer=css:.class-card[data-class="archer"]
...    mage=css:.class-card[data-class="mage"]
...    barbarian=css:.class-card[data-class="barbarian"]
...    putrid=css:.class-card[data-class="putrid"]
...    mimic=css:.class-card[data-class="mimic"]
...    crazy=css:.class-card[data-class="crazy"]
...    spark=css:.class-card[data-class="spark"]
...    samurai=css:.class-card[data-class="samurai"]
...    singularity=css:.class-card[data-class="singularity"]

${START_BUTTON}              id:btn-start

# Modal "Atualização" com recompensa (botão Coletar)
${UPDATE_REWARD_COLLECT}     css:.update-reward-collect

# Home do jogo (continuar jogo): foto, nome do personagem e menu de baixo
${HUD_PLAYER_AVATAR}         css:#hud-screen .hud-avatar
${HUD_PLAYER_NAME}           css:#hud-screen .hud-name
${HUD_NAVIGATION}            css:#hud-screen .hud-navigation
${HUD_PLAYER_LEVEL}          id:hud-level

&{HUD_NAV_ITEMS}
...    Personagem=css:#hud-screen .nav-item[data-view="character"]
...    Dungeons=css:#hud-screen .nav-item[data-view="dungeon"]
...    Cidade=css:#hud-screen .nav-item[data-view="city"]
...    Fazenda=css:#hud-screen .nav-item[data-view="farm"]
...    PVP=css:#hud-screen .nav-item[data-view="pvp"]
...    Cooperativo=css:#hud-screen .nav-item[data-view="coop"]
# Tela Personagem (menu de baixo > Personagem)
${CHARACTER_LEVEL}           css:#hud-screen .character-level
${CHARACTER_GOLD}            css:#hud-screen .character-gold
${CHARACTER_HP_TEXT}         css:#hud-screen .character-bars .character-bar:first-child .character-text
${CHARACTER_TAB_STATUS}      css:#hud-screen .character-tab[data-tab="status"]
${CHARACTER_TAB_EQUIPPED}    css:#hud-screen .character-tab[data-tab="equipped"]
${INVENTORY_ITEM}            css:#hud-screen .inventory-slot.has-item
${EQUIP_BUTTON}              css:#hud-screen .equip-button

# Espaços de equipamento (aba Equipados): nome no teste = data-slot no jogo
&{EQUIPMENT_SLOTS}
...    arma=weapon
...    capacete=helmet
...    peitoral=chest
...    calca=leg
...    bota=boot
...    anel=ring
...    amuleto=amulet

# Abas do inventário: anel e amuleto ficam juntos em "Acessórios"
&{INVENTORY_TABS}
...    arma=weapon
...    capacete=helmet
...    peitoral=chest
...    calca=leg
...    bota=boot
...    acessorio=accessory

# Dungeon
# Abaixo disso o teste cura antes de entrar ou de seguir para o próximo andar
${VIDA_MINIMA_PERCENTUAL}    30
${DUNGEON_ENTER_BUTTON}      css:#hud-screen .dungeon-enter
${PLAYER_HP_TEXT}            id:hp-text
${MONSTER_NAME}              css:.monster-panel .monster-name
${MONSTER_HP_TEXT}           id:monster-hp-text

# Modais do fim de cada andar
${REWARD_MODAL}              css:.reward-modal:not(.levelup-modal)
${REWARD_CONTINUE}           css:.reward-action-continue
${REWARD_EXIT}               css:.reward-action-exit
${REWARD_INVENTORY}          css:.reward-action-inventory
${REWARD_COLLECT}            css:.reward-collect, .reward-collect-action
${LEVELUP_CLOSE}             css:.levelup-modal .modal-close
${DUNGEON_COMPLETE_BUTTON}   css:.dungeon-complete-button

# Cura na tela Personagem (aba de itens do inventário)
${CHARACTER_CLOSE}           css:#hud-screen .character-close
${INVENTORY_TAB_ITEMS}       css:#hud-screen .inventory-tab[data-tab="item"]
# O clique vai no quadradinho do item (o slot), não na imagem dentro dele
${INVENTORY_POTION}          xpath://*[@id="hud-screen"]//div[contains(@class,"inventory-slot") and contains(@class,"has-item")][img[contains(@alt,"Poção")]]
${MAX_HEAL_BUTTON}           css:#hud-screen .max-heal-button
${USE_POTION_BUTTON}         css:#hud-screen .use-potion-button

# Loja: Cidade > Mercado > Comprar
${MARKET_BUY_OPTION}         css:#hud-screen .city-action[data-view="market-buy"]
${MARKET_QTY_INPUT}          css:#hud-screen .market-buy-qty-input
${MARKET_GOLD}               css:#hud-screen .market-buy-info .market-buy-section:first-child .value
${MARKET_PRICE}              css:#hud-screen .market-buy-total
${MARKET_BUY_BUTTON}         css:#hud-screen .market-buy-button
${MARKET_CLOSE}              css:#hud-screen .market-close
${MARKET_EMPTY}              css:#hud-screen .market-buy-empty
${GAME_TOAST}                css:.game-toast

# Itens da loja: nome no teste = aba e id do item no jogo
&{MARKET_ITEMS}
...    pocao_pequena=item:smallPotion

# Enfermaria: Cidade > Saúde > Ir para Enfermaria > Curar Agora
${HOSPITAL_OPTION}           css:#hud-screen .city-action[data-view="hospital"]
${HOSPITAL_MODAL}            css:.hospital-modal
${HOSPITAL_GOLD}             id:hospital-gold
${HOSPITAL_INSTANT_HEAL}     css:.hospital-modal .hospital-instant
${HOSPITAL_CLOSE}            css:.hospital-modal .hospital-close

# Salvar o jogo (hud-toolbar, canto superior direito; some durante o combate)
${HUD_TOOLBAR_TOGGLE}        css:#hud-screen #btn-toolbar-toggle
${HUD_SAVE_BUTTON}           css:#hud-screen #btn-save
# Botões de fechar das telas que podem cobrir a toolbar
${HUD_OPEN_WINDOW_CLOSE}     css:#hud-screen .city-close, #hud-screen .character-close, #hud-screen .dungeon-close

# Quantas vezes a dungeon é repetida (pode trocar na linha de comando:
# robot -v RODADAS_DUNGEON:3 tests/dungeon.robot)
${RODADAS_DUNGEON}           10

# Avisos da enfermaria
${HOSPITAL_TOAST_RESULT}     xpath://*[contains(@class,"game-toast")][contains(.,"Vida restaurada") or contains(.,"Ouro insuficiente")]
${TOAST_OURO_INSUFICIENTE}   xpath://*[contains(@class,"game-toast")][contains(.,"Ouro insuficiente")]

# Pular dungeon (liberado depois de concluir a mesma dungeon 3 vezes)
${DUNGEON_SKIP_BUTTON}            css:#hud-screen .dungeon-skip
${DUNGEON_SKIP_CONFIRM}           xpath://div[contains(@class,"continue-modal")][h2[contains(.,"Pular Dungeon")]]//button[contains(@class,"continue-yes")]
${DUNGEON_SKIP_RESULT_TITLE}      css:.reward-modal-overlay .reward-title
${DUNGEON_SKIP_RESULT_VALUES}     css:.reward-modal-overlay .reward-value
${DUNGEON_SKIP_RESULT_CONTINUE}   css:.reward-modal-overlay .reward-collect

# Dungeon escolhida para o teste: uma chave de &{DUNGEONS} ou o id do jogo
# (pode trocar na linha de comando: robot -v DUNGEON_ESCOLHIDA:caverna_1 ...)
${DUNGEON_ESCOLHIDA}         bosque_1

# Dungeons do jogo: nome no teste = id no jogo (nível mínimo entre parênteses)
&{DUNGEONS}
...    bosque_1=forest_1              # (1)
...    bosque_2=forest_2              # (3)
...    bosque_3=forest_3              # (7)
...    bosque_chefe=forest_boss       # (10)
...    caverna_1=cave_1               # (13)
...    caverna_2=cave_2               # (15)
...    caverna_3=cave_3               # (18)
...    caverna_chefe=cave_boss        # (20)
...    caverna_4=cave_4               # (23)
...    caverna_5=cave_5               # (25)
...    caverna_6=cave_6               # (27)
...    caverna_chefe_2=cave_boss2     # (30)
...    oceano_1=ocean_1               # (33)
...    oceano_2=ocean_2               # (35)
...    oceano_3=ocean_3               # (37)
...    oceano_chefe=ocean_boss        # (40)
...    deserto_1=desert_1             # (43)
...    deserto_2=desert_2             # (45)
...    deserto_3=desert_3             # (47)
...    deserto_chefe=desert_boss      # (50)
...    vulcao_1=vulcan_1              # (53)
...    vulcao_2=vulcan_2              # (55)
...    vulcao_3=vulcan_3              # (57)
...    vulcao_chefe=vulcan_boss       # (60)
...    mansao_1=mansion_1             # (63)
...    mansao_2=mansion_2             # (65)
...    mansao_3=mansion_3             # (67)
...    mansao_chefe=mansion_boss      # (70)
...    floresta_1=Floresta_1          # (73)
...    floresta_2=Floresta_2          # (75)
...    floresta_3=Floresta_3          # (77)
...    floresta_chefe=Floresta_boss   # (80)
...    inferno_1=hell_1               # (83)
...    inferno_2=hell_2               # (85)
...    inferno_3=hell_3               # (87)
...    inferno_chefe=Hell_boss        # (90)

# Paginação da tela de Dungeons
${DUNGEON_PREV_PAGE}         css:#hud-screen .dungeon-prev
${DUNGEON_NEXT_PAGE}         css:#hud-screen .dungeon-next

# Mercado > Vender
${MARKET_SELL_OPTION}        css:#hud-screen .city-action[data-view="market"]
${MARKET_SELL_WINDOW}        css:#hud-screen .market-window
${MARKET_SELL_ITEMS}         css:#hud-screen .market-item
${MARKET_SELL_BUTTON}        css:#hud-screen .market-sell-button
${MARKET_SELL_EMPTY}         css:#hud-screen .market-empty

# PVP (só a entrada na fila)
${PVP_LOBBY_ENTER}           css:#hud-screen .pvp-lobby-enter-button
${PVP_CHOICE_FREE}           css:.pvp-choice-btn[data-choice="free"]
${PVP_JOIN}                  css:#hud-screen .pvp-join-button
${PVP_SEARCHING}             css:#hud-screen .pvp-searching
${PVP_CANCEL}                css:#hud-screen .pvp-cancel-button
${PVP_CLOSE}                 css:#hud-screen .pvp-close
