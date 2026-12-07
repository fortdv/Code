const catalogue = document.querySelector('#catalogue');
const search = document.querySelector('#search');
const category = document.querySelector('#category');
const count = document.querySelector('#count');
const error = document.querySelector('#error');
const searchForm = document.querySelector('#search-form');
let documents = [];

function render() {
  const query = search.value.trim().toLocaleLowerCase('es');
  const selectedCategory = category.value;
  const visible = documents.filter((item) => {
    const text = `${item.titulo} ${item.categoria}`.toLocaleLowerCase('es');
    return text.includes(query) && (!selectedCategory || item.categoria === selectedCategory);
  });

  count.textContent = `${visible.length} ${visible.length === 1 ? 'documento disponible' : 'documentos disponibles'}`;
  catalogue.replaceChildren();

  if (!visible.length) {
    const empty = document.createElement('p');
    empty.className = 'empty';
    empty.textContent = 'No hay documentos que coincidan con los filtros.';
    catalogue.append(empty);
    return;
  }

  visible.forEach((item) => {
    const card = document.createElement('article');
    card.className = 'document-card';

    const icon = document.createElement('span');
    icon.className = 'file-icon';
    icon.textContent = item.formato;

    const details = document.createElement('div');
    const title = document.createElement('h3');
    const meta = document.createElement('div');
    const badge = document.createElement('span');
    const date = document.createElement('span');

    title.textContent = item.titulo;
    meta.className = 'doc-meta';
    badge.className = 'badge';
    badge.textContent = item.categoria;
    date.textContent = `Actualizado ${item.actualizado}`;

    meta.append(badge, date);
    details.append(title, meta);
    card.append(icon, details);
    catalogue.append(card);
  });
}

async function loadCatalogue() {
  try {
    const response = await fetch('/api/documentos');
    if (!response.ok) throw new Error(`La API respondió ${response.status}`);

    const data = await response.json();
    documents = data.documentos;
    [...new Set(documents.map((document) => document.categoria))]
      .sort((a, b) => a.localeCompare(b, 'es'))
      .forEach((value) => {
        const option = document.createElement('option');
        option.value = value;
        option.textContent = value;
        category.append(option);
      });

    error.hidden = true;
    render();
  } catch (cause) {
    count.textContent = 'No se pudieron cargar los documentos';
    error.hidden = false;
    error.textContent = `No fue posible consultar el catálogo. Comprueba que los servicios estén activos. (${cause.message})`;
  }
}

search.addEventListener('input', render);
category.addEventListener('change', render);
searchForm.addEventListener('submit', (event) => {
  event.preventDefault();
  render();
  document.querySelector('#catalogo').scrollIntoView({ behavior: 'smooth', block: 'start' });
});
document.querySelector('#clear').addEventListener('click', () => {
  search.value = '';
  category.value = '';
  render();
});

loadCatalogue();
