-- =======================================================
-- SCRIPT DE INICIALIZAÇÃO DO BANCO DE DADOS - HOJEÉONDE
-- =======================================================

-- 1. Criação do Banco de Dados
CREATE DATABASE IF NOT EXISTS hojeeonde;
USE hojeeonde;

-- 2. Tabela de Usuários
CREATE TABLE IF NOT EXISTS usuarios (
    id CHAR(36) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    tipo_conta VARCHAR(20) DEFAULT 'user',
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Tabela de Eventos
CREATE TABLE IF NOT EXISTS eventos (
    id CHAR(36) PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    descricao TEXT NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    data_evento DATETIME NOT NULL,
    local VARCHAR(255) NOT NULL,
    latitude DOUBLE NOT NULL,
    longitude DOUBLE NOT NULL,
    organizador_id CHAR(36) NOT NULL,
    numero_curtidas INT DEFAULT 0,
    numero_comentarios INT DEFAULT 0,
    imagem_url VARCHAR(255) NULL,
    esta_curtido TINYINT(1) DEFAULT 0,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (organizador_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Tabela de Curtidas (Relacionamento N:M para controle real de curtidas - Opcional/Preparação para o futuro)
CREATE TABLE IF NOT EXISTS curtidas_eventos (
    usuario_id CHAR(36) NOT NULL,
    evento_id CHAR(36) NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (usuario_id, evento_id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Inserção de Dados Iniciais de Teste
-- Obs: IDs estáticos para garantir consistência com o mock do aplicativo
INSERT IGNORE INTO usuarios (id, nome, email, senha_hash, tipo_conta) VALUES
('1', 'Usuário Padrão', 'usuario@teste.com', 'senha123', 'user'),
('2', 'Organizador Exemplo', 'organizador@teste.com', 'senha123', 'organizer');

INSERT IGNORE INTO eventos (id, titulo, descricao, categoria, data_evento, local, latitude, longitude, organizador_id, numero_curtidas, numero_comentarios) VALUES
('1', 'Festival de Verão 2024', 'O maior festival de música do ano', 'show', DATE_ADD(NOW(), INTERVAL 7 DAY), 'Parque do Povo, São Paulo', -23.5505, -46.6333, '2', 234, 45),
('2', 'Corrida Noturna 5km', 'Corrida beneficente', 'corrida', DATE_ADD(NOW(), INTERVAL 3 DAY), 'Parque Ibirapuera, São Paulo', -23.5874, -46.6576, '2', 89, 12);
