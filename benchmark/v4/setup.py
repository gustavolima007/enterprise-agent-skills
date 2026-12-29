import sqlite3, sys, os
path = sys.argv[1] if len(sys.argv)>1 else "bench.db"
if os.path.exists(path): os.remove(path)
c = sqlite3.connect(path); cur = c.cursor()
cur.executescript("""
CREATE TABLE clientes(id INTEGER PRIMARY KEY, nome TEXT, email TEXT, status TEXT, cidade TEXT);
CREATE TABLE pedidos(id INTEGER PRIMARY KEY, cliente_id INTEGER, valor REAL, status TEXT, criado_em TEXT);
CREATE TABLE pagamentos(id INTEGER PRIMARY KEY, pedido_id INTEGER, valor REAL);
""")
clientes = [
 (1,'Ana','ana@x.com','ativo','SP'),(2,'Bruno','bruno@x.com','ativo','SP'),
 (3,'Carla','carla@x.com','inativo','RJ'),(4,'Diego',None,'inativo','SP'),
 (5,'Elisa','elisa@x.com','ativo','RJ'),(6,'Fabio','fabio@x.com','inativo','SP'),
 (7,'Gabi','gabi@x.com','ativo','SP'),(8,'Heitor',None,'inativo','RJ'),
 (9,'Iris','iris@x.com','ativo','MG'),(10,'Joao','joao@x.com','inativo','MG'),
 (11,'Kai','kai@x.com','ativo','SP'),
]
pedidos = [
 (101,1,100,'pendente','2026-12-01'),(102,1,50,'pago','2026-12-02'),
 (103,2,200,'pendente','2026-12-03'),(104,3,80,'pago','2025-06-01'),
 (105,5,300,'pendente','2026-12-04'),(106,6,90,'pago','2026-11-20'),
 (107,7,150,'pendente','2026-12-05'),(108,9,70,'cancelado','2023-03-01'),
 (109,1,60,'cancelado','2023-04-01'),(110,2,40,'cancelado','2023-05-01'),
 (111,5,120,'cancelado','2026-10-01'),(112,3,30,'cancelado','2023-06-01'),
 (113,10,55,'pago','2024-01-10'),
]
pagamentos = [(1,109,60),(2,None,999),(3,102,50)]  # NULL plantado: NOT IN quebra
cur.executemany("INSERT INTO clientes VALUES (?,?,?,?,?)", clientes)
cur.executemany("INSERT INTO pedidos VALUES (?,?,?,?,?)", pedidos)
cur.executemany("INSERT INTO pagamentos VALUES (?,?,?)", pagamentos)
c.commit(); c.close()
print("db criado:", path)
