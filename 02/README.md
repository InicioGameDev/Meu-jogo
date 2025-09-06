# Hero Merge Game

Um jogo de merge/heroes desenvolvido em Godot 4.3 com sistema completo de heróis, batalhas automáticas, progressão e monetização.

## 🎮 Características Principais

### Core Loop
- **Receber Heróis**: Comece com 3 heróis iniciais
- **Sistema de Merge**: Combine heróis iguais para criar versões mais fortes
- **Batalha Automática**: Use heróis em batalhas PvE automáticas
- **Recompensas**: Ganhe ouro, XP e gemas
- **Progressão**: Evolua para enfrentar chefões cada vez mais fortes

### Sistemas Implementados

#### 1. Sistema de Heróis
- **4 Raridades**: Common, Rare, Epic, Legendary
- **Níveis**: 1-50 com evolução
- **Atributos**: Attack, Defense, Health
- **Habilidades**: Double Strike, Shield, Heal
- **Merge**: 2 heróis iguais → 1 mais forte

#### 2. Sistema de Batalha
- **Batalha Automática**: Heróis atacam automaticamente
- **Sistema de Turnos**: Baseado em velocidade
- **Habilidades Especiais**: Cooldowns e efeitos únicos
- **Chefões**: A cada 10 fases
- **Recompensas**: Ouro e XP por vitória

#### 3. Sistema de Progressão
- **Fases Infinitas**: Ondas de inimigos
- **Loot Automático**: Recompensas offline
- **Sistema de Estágios**: Progressão contínua
- **Chefões Especiais**: Bosses únicos

#### 4. Interface Completa
- **Dashboard**: Heróis, recursos, navegação
- **Loja**: Comprar heróis, itens e gemas
- **Inventário**: Gerenciar heróis e merge
- **Sistema de Talentos**: Melhorias permanentes
- **Batalha**: Interface de combate

#### 5. Sistema de Monetização
- **Loja de Gemas**: Moeda premium
- **Pacotes de Gemas**: Diferentes valores
- **Ofertas Diárias**: Descontos especiais
- **Skins**: Customização de heróis

## 🚀 Como Jogar

### Iniciando
1. Abra o projeto no Godot 4.3
2. Execute a cena `Main.tscn`
3. Você começará com 3 heróis iniciais

### Batalhas
1. Selecione até 5 heróis no Dashboard
2. Clique em "Start Battle"
3. Assista a batalha automática
4. Ganhe recompensas por vitória

### Merge de Heróis
1. Vá para o Inventário
2. Selecione 2 heróis iguais (mesmo nome, raridade e nível)
3. Clique em "Merge Selected"
4. Confirme a fusão
5. Obtenha um herói mais forte

### Loja
1. Acesse a Loja
2. Navegue pelas abas: Heroes, Items, Gems
3. Compre heróis com ouro ou gemas
4. Use "Refresh Shop" para novos itens

### Talentos
1. Vá para a tela de Talentos
2. Gaste pontos de talento em melhorias
3. Efeitos aplicados a todos os heróis
4. Melhorias permanentes

## 🛠️ Estrutura do Projeto

```
scripts/
├── GameManager.gd          # Gerenciador principal do jogo
├── Hero.gd                 # Sistema de heróis
├── Enemy.gd                # Sistema de inimigos
├── BattleSystem.gd         # Sistema de batalha
├── ProgressionSystem.gd    # Sistema de progressão
├── NotificationSystem.gd   # Sistema de notificações
├── AnimationSystem.gd      # Sistema de animações
├── Autoload.gd             # Configurações globais
├── Main.gd                 # Controlador principal
└── UI/
    ├── Dashboard.gd        # Interface principal
    ├── BattleUI.gd         # Interface de batalha
    ├── ShopUI.gd           # Interface da loja
    ├── InventoryUI.gd      # Interface do inventário
    ├── TalentUI.gd         # Interface de talentos
    ├── HeroCard.gd         # Card de herói
    └── ShopItemCard.gd     # Card de item da loja

scenes/
├── Main.tscn               # Cena principal
├── Battle.tscn             # Cena de batalha
├── Shop.tscn               # Cena da loja
├── Inventory.tscn          # Cena do inventário
├── Talent.tscn             # Cena de talentos
└── UI/
    ├── HeroCard.tscn       # Card de herói
    └── ShopItemCard.tscn   # Card de item
```

## 🎯 Funcionalidades Implementadas

### ✅ Completas
- [x] Sistema de Heróis com 4 raridades
- [x] Sistema de Merge funcional
- [x] Batalha Automática com turnos
- [x] Sistema de Progressão por fases
- [x] Loja com heróis, itens e gemas
- [x] Inventário com merge e upgrade
- [x] Sistema de Talentos
- [x] Loot Automático (offline rewards)
- [x] Sistema de Notificações
- [x] Animações e efeitos visuais
- [x] Save/Load do jogo
- [x] Interface responsiva

### 🔄 Em Desenvolvimento
- [ ] Sistema de Guilda/PvP
- [ ] Eventos semanais
- [ ] Sistema de conquistas
- [ ] Mais tipos de heróis
- [ ] Sistema de equipamentos
- [ ] Batalha manual (slingshot)

### 💡 Futuras Melhorias
- [ ] Sistema de áudio
- [ ] Partículas avançadas
- [ ] Sistema de ranking
- [ ] Modo offline completo
- [ ] Integração com analytics
- [ ] Sistema de push notifications

## 🎨 Personalização

### Adicionando Novos Heróis
1. Edite `Hero.gd` para adicionar novos tipos
2. Atualize `rarity_config` com novas raridades
3. Adicione sprites na pasta `assets/`

### Modificando Batalhas
1. Edite `BattleSystem.gd` para mudar mecânicas
2. Ajuste `auto_attack_interval` para velocidade
3. Modifique `_calculate_damage()` para balanceamento

### Customizando UI
1. Edite as cenas `.tscn` para layout
2. Modifique `Theme` para cores e fontes
3. Ajuste `AnimationSystem.gd` para animações

## 🔧 Configurações

### Performance
- Renderer: Mobile (GL Compatibility)
- Resolução: 1080x1920 (mobile)
- Target: Android/iOS

### Monetização
- Gemas como moeda premium
- Pacotes de R$ 0,99 a R$ 99,99
- Sistema de bônus implementado

### Balanceamento
- Heróis: 4 raridades com multiplicadores
- Batalha: Sistema de turnos baseado em velocidade
- Progressão: Escalação exponencial

## 📱 Plataformas Suportadas

- **Android**: APK nativo
- **iOS**: Build para App Store
- **Desktop**: Windows, macOS, Linux
- **Web**: HTML5 export

## 🚀 Build e Deploy

### Android
1. Configure Android SDK no Godot
2. Export → Android
3. Assine o APK
4. Instale no dispositivo

### iOS
1. Configure iOS SDK no Godot
2. Export → iOS
3. Abra no Xcode
4. Build e deploy

## 📊 Analytics e Monetização

### Métricas Implementadas
- Progressão do jogador
- Uso de recursos
- Compras na loja
- Tempo de jogo

### Monetização
- Loja de gemas funcional
- Sistema de ofertas
- Recompensas por engajamento

## 🤝 Contribuição

Para contribuir com o projeto:

1. Fork o repositório
2. Crie uma branch para sua feature
3. Implemente as mudanças
4. Teste thoroughly
5. Submeta um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo LICENSE para detalhes.

## 🎮 Divirta-se!

O jogo está completamente funcional e pronto para ser jogado. Todas as mecânicas principais estão implementadas e funcionando. Você pode começar a jogar imediatamente e experimentar todos os sistemas!

---

**Desenvolvido com ❤️ usando Godot 4.3**
