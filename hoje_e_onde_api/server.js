const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid'); // Para gerar os IDs no padrão CHAR(36)
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const JWT_SECRET = 'super_secret_hoje_e_onde'; // Em produção usar process.env.JWT_SECRET

const app = express();
app.use(cors());
app.use(express.json()); // Permite que a API receba dados no formato JSON

// 1. Configuração da Conexão com o MySQL
// ATENÇÃO: Troque a senha abaixo pela senha do seu MySQL local
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root', // Seu usuário do MySQL
    password: 'Senha123', // Coloque sua senha do banco de dados
    database: 'hojeeonde'
});

db.connect((err) => {
    if (err) {
        console.error('Erro ao conectar no banco de dados:', err);
        return;
    }
    console.log('Conectado ao banco de dados MySQL - HojeÉOnde!');
});

// ==========================================
// ROTAS DA API
// ==========================================

// Rota de Teste para ver se a API está online
app.get('/', (req, res) => {
    res.send('API do HojeÉOnde está rodando!');
});

// 2. ROTA: Cadastrar Usuário
app.post('/api/auth/cadastrar', async (req, res) => {
    const { nome, email, senha } = req.body;
    const id = uuidv4(); // Gera um UUID único

    try {
        // Hash da senha com bcrypt
        const saltRounds = 10;
        const senhaHash = await bcrypt.hash(senha, saltRounds);

        const query = 'INSERT INTO usuarios (id, nome, email, senha_hash) VALUES (?, ?, ?, ?)';

        db.query(query, [id, nome, email, senhaHash], (err, result) => {
            if (err) {
                console.error(err);
                return res.status(500).json({ erro: 'Erro ao cadastrar usuário' });
            }
            res.status(201).json({ mensagem: 'Usuário cadastrado com sucesso!', id: id });
        });
    } catch (error) {
        console.error('Erro ao gerar hash da senha:', error);
        res.status(500).json({ erro: 'Erro interno no servidor' });
    }
});

// 3. ROTA: Fazer Login
app.post('/api/auth/login', (req, res) => {
    const { email, senha } = req.body;

    // Busca o usuário apenas pelo email
    const query = 'SELECT id, nome, email, tipo_conta, senha_hash FROM usuarios WHERE email = ?';

    db.query(query, [email], async (err, results) => {
        if (err) return res.status(500).json({ erro: 'Erro no servidor' });

        if (results.length > 0) {
            const usuario = results[0];

            // Compara a senha enviada com o hash salvo no banco
            const senhaValida = await bcrypt.compare(senha, usuario.senha_hash);

            if (senhaValida) {
                // Gera o token JWT
                const token = jwt.sign(
                    { id: usuario.id, email: usuario.email },
                    JWT_SECRET,
                    { expiresIn: '7d' } // Token expira em 7 dias
                );

                // Remove o hash da senha antes de retornar os dados
                delete usuario.senha_hash;

                res.json({
                    mensagem: 'Login realizado com sucesso',
                    usuario: usuario,
                    token: token
                });
            } else {
                // Senha incorreta
                res.status(401).json({ erro: 'Email ou senha incorretos' });
            }
        } else {
            // Não achou o email
            res.status(401).json({ erro: 'Email ou senha incorretos' });
        }
    });
});

// 4. ROTA: Listar todos os Eventos (Para a Home do App)
app.get('/api/eventos', (req, res) => {
    const { lat, lng, radius, categoria } = req.query;

    let baseQuery = '';
    let params = [];

    if (lat && lng) {
        const rad = radius ? parseFloat(radius) : 50; // Raio padrão de 50km
        baseQuery = `
            SELECT *, 
            ( 6371 * acos( cos( radians(?) ) * cos( radians( latitude ) ) * cos( radians( longitude ) - radians(?) ) + sin( radians(?) ) * sin( radians( latitude ) ) ) ) AS distancia 
            FROM eventos
        `;
        params.push(lat, lng, lat);

        if (categoria) {
            baseQuery += ` WHERE categoria = ?`;
            params.push(categoria);
        }

        baseQuery += ` HAVING distancia <= ? ORDER BY distancia ASC`;
        params.push(rad);
    } else {
        baseQuery = 'SELECT * FROM eventos';
        if (categoria) {
            baseQuery += ' WHERE categoria = ?';
            params.push(categoria);
        }
        baseQuery += ' ORDER BY data_evento ASC';
    }

    db.query(baseQuery, params, (err, results) => {
        if (err) {
            console.error('Erro ao buscar eventos:', err);
            return res.status(500).json({ erro: 'Erro ao buscar eventos' });
        }
        res.json(results);
    });
});

// 5. ROTA: Cadastrar Novo Evento
app.post('/api/eventos', (req, res) => {
    const { titulo, descricao, categoria, data_evento, local, latitude, longitude, organizador_id, imagem_url } = req.body;

    if (!titulo || !descricao || !categoria || !data_evento || !local || !organizador_id) {
        return res.status(400).json({ erro: 'Campos obrigatórios ausentes' });
    }

    const id = uuidv4();
    const query = `
        INSERT INTO eventos 
        (id, titulo, descricao, categoria, data_evento, local, latitude, longitude, organizador_id, numero_curtidas, numero_comentarios, imagem_url, esta_curtido) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, ?, 0)
    `;

    db.query(query, [id, titulo, descricao, categoria, data_evento, local, latitude || 0, longitude || 0, organizador_id, imagem_url || null], (err, result) => {
        if (err) {
            console.error('Erro ao cadastrar evento:', err);
            return res.status(500).json({ erro: 'Erro ao cadastrar evento' });
        }
        res.status(201).json({ mensagem: 'Evento cadastrado com sucesso!', id: id });
    });
});

// 6. ROTA: Listar Eventos por Categoria (deve vir ANTES de /:id)
app.get('/api/eventos/categoria/:categoria', (req, res) => {
    const { categoria } = req.params;
    const query = 'SELECT * FROM eventos WHERE categoria = ? ORDER BY data_evento ASC';

    db.query(query, [categoria], (err, results) => {
        if (err) {
            console.error('Erro ao buscar eventos por categoria:', err);
            return res.status(500).json({ erro: 'Erro ao buscar eventos' });
        }
        res.json(results);
    });
});

// 7. ROTA: Listar Eventos por Organizador (deve vir ANTES de /:id)
app.get('/api/eventos/organizador/:organizadorId', (req, res) => {
    const { organizadorId } = req.params;
    const query = 'SELECT * FROM eventos WHERE organizador_id = ? ORDER BY data_evento ASC';

    db.query(query, [organizadorId], (err, results) => {
        if (err) {
            console.error('Erro ao buscar eventos por organizador:', err);
            return res.status(500).json({ erro: 'Erro ao buscar eventos' });
        }
        res.json(results);
    });
});

// 8. ROTA: Buscar Evento por ID (deve vir DEPOIS das rotas específicas)
app.get('/api/eventos/:id', (req, res) => {
    const { id } = req.params;
    const query = 'SELECT * FROM eventos WHERE id = ?';

    db.query(query, [id], (err, results) => {
        if (err) {
            console.error('Erro ao buscar evento:', err);
            return res.status(500).json({ erro: 'Erro no servidor' });
        }
        if (results.length === 0) {
            return res.status(404).json({ erro: 'Evento não encontrado' });
        }
        res.json(results[0]);
    });
});

// 7. ROTA: Atualizar Evento
app.put('/api/eventos/:id', (req, res) => {
    const { id } = req.params;
    const { titulo, descricao, categoria, data_evento, local, latitude, longitude, imagem_url } = req.body;

    if (!titulo || !descricao || !categoria || !data_evento || !local) {
        return res.status(400).json({ erro: 'Campos obrigatórios ausentes' });
    }

    const query = `
        UPDATE eventos 
        SET titulo = ?, descricao = ?, categoria = ?, data_evento = ?, local = ?, latitude = ?, longitude = ?, imagem_url = ?
        WHERE id = ?
    `;

    db.query(query, [titulo, descricao, categoria, data_evento, local, latitude || 0, longitude || 0, imagem_url || null, id], (err, result) => {
        if (err) {
            console.error('Erro ao atualizar evento:', err);
            return res.status(500).json({ erro: 'Erro ao atualizar evento' });
        }
        if (result.affectedRows === 0) {
            return res.status(404).json({ erro: 'Evento não encontrado' });
        }
        res.json({ mensagem: 'Evento atualizado com sucesso!' });
    });
});

// 8. ROTA: Deletar Evento
app.delete('/api/eventos/:id', (req, res) => {
    const { id } = req.params;
    const query = 'DELETE FROM eventos WHERE id = ?';

    db.query(query, [id], (err, result) => {
        if (err) {
            console.error('Erro ao deletar evento:', err);
            return res.status(500).json({ erro: 'Erro ao deletar evento' });
        }
        if (result.affectedRows === 0) {
            return res.status(404).json({ erro: 'Evento não encontrado' });
        }
        res.json({ mensagem: 'Evento excluído com sucesso!' });
    });
});

// 9. ROTA: Curtir/Descurtir Evento (Alterna curtida)
app.post('/api/eventos/:id/curtir', (req, res) => {
    const { id } = req.params;
    const { usuario_id } = req.body;

    if (usuario_id) {
        // Modo Robusto: Usar tabela curtidas_eventos
        const checkQuery = 'SELECT * FROM curtidas_eventos WHERE usuario_id = ? AND evento_id = ?';
        db.query(checkQuery, [usuario_id, id], (err, results) => {
            if (err) {
                console.error(err);
                return res.status(500).json({ erro: 'Erro ao processar curtida' });
            }

            if (results.length > 0) {
                // Já curtiu, então descurte
                db.beginTransaction((transactionErr) => {
                    if (transactionErr) return res.status(500).json({ erro: 'Erro de transação' });

                    db.query('DELETE FROM curtidas_eventos WHERE usuario_id = ? AND evento_id = ?', [usuario_id, id], (delErr) => {
                        if (delErr) {
                            return db.rollback(() => res.status(500).json({ erro: 'Erro ao remover curtida' }));
                        }

                        db.query('UPDATE eventos SET numero_curtidas = GREATEST(0, numero_curtidas - 1), esta_curtido = 0 WHERE id = ?', [id], (upErr) => {
                            if (upErr) {
                                return db.rollback(() => res.status(500).json({ erro: 'Erro ao atualizar contador de curtidas' }));
                            }

                            db.commit((commitErr) => {
                                if (commitErr) {
                                    return db.rollback(() => res.status(500).json({ erro: 'Erro ao salvar transação' }));
                                }
                                res.json({ curtido: false, mensagem: 'Curtida removida com sucesso!' });
                            });
                        });
                    });
                });
            } else {
                // Ainda não curtiu, então adiciona
                db.beginTransaction((transactionErr) => {
                    if (transactionErr) return res.status(500).json({ erro: 'Erro de transação' });

                    db.query('INSERT INTO curtidas_eventos (usuario_id, evento_id) VALUES (?, ?)', [usuario_id, id], (insErr) => {
                        if (insErr) {
                            return db.rollback(() => res.status(500).json({ erro: 'Erro ao adicionar curtida' }));
                        }

                        db.query('UPDATE eventos SET numero_curtidas = numero_curtidas + 1, esta_curtido = 1 WHERE id = ?', [id], (upErr) => {
                            if (upErr) {
                                return db.rollback(() => res.status(500).json({ erro: 'Erro ao atualizar contador de curtidas' }));
                            }

                            db.commit((commitErr) => {
                                if (commitErr) {
                                    return db.rollback(() => res.status(500).json({ erro: 'Erro ao salvar transação' }));
                                }
                                res.json({ curtido: true, mensagem: 'Evento curtido com sucesso!' });
                            });
                        });
                    });
                });
            }
        });
    } else {
        // Modo Simples: Apenas inverte o esta_curtido na tabela eventos
        db.query('SELECT esta_curtido FROM eventos WHERE id = ?', [id], (err, results) => {
            if (err) return res.status(500).json({ erro: 'Erro no servidor' });
            if (results.length === 0) return res.status(404).json({ erro: 'Evento não encontrado' });

            const novoStatus = results[0].esta_curtido === 1 ? 0 : 1;
            const alteracao = novoStatus === 1 ? 1 : -1;

            const query = `
                UPDATE eventos 
                SET esta_curtido = ?, numero_curtidas = GREATEST(0, numero_curtidas + ?) 
                WHERE id = ?
            `;

            db.query(query, [novoStatus, alteracao, id], (upErr) => {
                if (upErr) return res.status(500).json({ erro: 'Erro ao atualizar curtida' });
                res.json({ curtido: novoStatus === 1, mensagem: 'Status da curtida alternado com sucesso!' });
            });
        });
    }
});

// ==========================================
// INICIANDO O SERVIDOR
// ==========================================
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Servidor rodando na porta ${PORT} 🚀`);
    console.log(`Acesse: http://localhost:${PORT}`);
});