# Pousada Gabriel - Sistema de Gerenciamento

Sistema completo de gerenciamento de pousada desenvolvido com Flutter, Riverpod e Firebase.

## Funcionalidades

- **Autenticação Segura**: Login com Firebase Auth, controle de sessão e recuperação de senha
- **Gestão de Hóspedes**: CRUD completo com busca, VIPs, lista negra e histórico
- **Gestão de Quartos**: CRUD com status em tempo real, comodidades e preços
- **Sistema de Reservas**: Check-in/check-out, transferência de quartos, pagamentos
- **Almoxarifado**: Controle de estoque, movimentações, alertas de estoque baixo
- **Dashboard**: Visão geral, hóspedes do dia, taxa de ocupação
- **Responsivo**: Funciona em mobile, tablet e desktop

## Tecnologias

- **Flutter 3.2+**: Framework de UI multiplataforma
- **Riverpod**: Gerenciamento de estado reativo
- **Firebase**: Auth, Firestore, Storage
- **Material 3**: Design system moderno
- **Go Router**: Navegação declarativa

## Configuração do Projeto

### Pré-requisitos

- Flutter SDK 3.2 ou superior
- Conta no Firebase
- Editor de código (VS Code, Android Studio)

### 1. Clonar o Repositório

```bash
git clone <repository-url>
cd pousada_gabriel
```

### 2. Instalar Dependências

```bash
flutter pub get
```

### 3. Configurar o Firebase

#### 3.1 Criar Projeto no Firebase

1. Acesse o [Firebase Console](https://console.firebase.google.com)
2. Clique em "Adicionar projeto"
3. Siga as instruções para criar o projeto

#### 3.2 Configurar FlutterFire CLI

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar Firebase no projeto
flutterfire configure --project=seu-projeto-firebase
```

Este comando vai gerar/atualizar o arquivo `lib/firebase_options.dart` automaticamente.

#### 3.3 Habilitar Autenticação

1. No Firebase Console, vá em "Authentication"
2. Clique em "Começar"
3. Habilite o provedor "E-mail/Senha"

#### 3.4 Criar Banco de Dados Firestore

1. No Firebase Console, vá em "Firestore Database"
2. Clique em "Criar banco de dados"
3. Selecione "Iniciar no modo de produção"
4. Escolha a localização mais próxima

#### 3.5 Aplicar Regras de Segurança

1. No Firestore, vá na aba "Regras"
2. Copie o conteúdo do arquivo `firestore.rules` deste projeto
3. Cole e publique as regras

### 4. Criar Usuário Administrador

Execute o script ou crie manualmente no Firebase Console:

1. No Firebase Console, vá em "Authentication"
2. Clique em "Adicionar usuário"
3. Adicione e-mail e senha do administrador

4. No Firestore, crie um documento na coleção `users`:

```json
{
  "email": "admin@pousadagabriel.com",
  "name": "Administrador",
  "role": "admin",
  "isActive": true,
  "createdAt": "<timestamp>",
  "lastLoginAt": null
}
```

O ID do documento deve ser o UID do usuário criado no Authentication.

### 5. Executar o Projeto

```bash
# Desenvolvimento
flutter run

# Web
flutter run -d chrome

# Build para produção
flutter build apk --release  # Android
flutter build ios --release  # iOS
flutter build web --release  # Web
```

## Estrutura do Projeto

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # App widget principal
├── firebase_options.dart        # Configurações Firebase
├── core/
│   ├── constants/               # Constantes da aplicação
│   ├── theme/                   # Tema e cores
│   ├── utils/                   # Utilitários
│   ├── validators/              # Validadores de formulário
│   ├── extensions/              # Extensions do Dart
│   └── errors/                  # Classes de exceção
├── features/
│   ├── auth/                    # Autenticação
│   ├── dashboard/               # Dashboard
│   ├── guests/                  # Gestão de hóspedes
│   ├── rooms/                   # Gestão de quartos
│   ├── reservations/            # Gestão de reservas
│   └── inventory/               # Almoxarifado
└── shared/
    ├── widgets/                 # Widgets compartilhados
    ├── providers/               # Providers globais
    └── services/                # Serviços compartilhados
```

## Níveis de Acesso

| Papel | Descrição |
|-------|-----------|
| `admin` | Acesso total ao sistema |
| `manager` | Gerencia quartos, estoque, usuários |
| `receptionist` | Gerencia hóspedes e reservas |
| `housekeeper` | Atualiza status de limpeza |
| `viewer` | Apenas visualização |

## Segurança

- Todas as senhas são gerenciadas pelo Firebase Auth
- Regras de segurança do Firestore restringem acesso por papel
- Logs de auditoria para ações importantes
- Validação de dados no cliente e servidor
- Proteção contra injeção de dados

## Personalização

### Alterar Nome da Pousada

Edite o arquivo `lib/core/constants/app_constants.dart`:

```dart
static const String appName = 'Sua Pousada';
```

### Alterar Cores

Edite o arquivo `lib/core/theme/app_colors.dart`:

```dart
static const Color primarySeed = Color(0xFF1A5F7A);  // Sua cor principal
```

### Adicionar Novos Tipos de Quarto

Edite `lib/core/constants/app_constants.dart`:

```dart
static const List<String> roomTypes = [
  'Standard',
  'Superior',
  // Adicione novos tipos aqui
];
```

## Suporte

Para dúvidas ou problemas:
- Abra uma issue no repositório
- Entre em contato com o desenvolvedor

## Licença

Este projeto é proprietário. Todos os direitos reservados.

---

Desenvolvido com Flutter e Firebase
