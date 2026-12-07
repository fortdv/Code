import unittest
from app import app
class ApiTests(unittest.TestCase):
 def setUp(self): self.client=app.test_client()
 def test_health(self):
  r=self.client.get('/health'); self.assertEqual(r.status_code,200); self.assertEqual(r.get_json()['status'],'ok')
 def test_catalogo_con_ocho_registros(self):
  r=self.client.get('/api/documentos'); self.assertEqual(r.status_code,200); self.assertEqual(r.get_json()['total'],8)
 def test_filtro_categoria(self):
  data=self.client.get('/api/documentos?categoria=Formularios').get_json(); self.assertEqual(data['total'],2)
 def test_busqueda_sin_coincidencias(self):
  data=self.client.get('/api/documentos?q=ninguno').get_json(); self.assertEqual(data['total'],0); self.assertEqual(data['documentos'],[])
 def test_id_inexistente(self): self.assertEqual(self.client.get('/api/documentos/DOC-999').status_code,404)
if __name__=='__main__': unittest.main(verbosity=2)
