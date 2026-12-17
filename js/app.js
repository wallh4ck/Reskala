"use strict";

const STORAGE_KEY = "reskala.db";
const SCHEMA_VERSION = 2;
const MAXIMUM_YIELD = 100000;
const CATEGORIES = ["Кофе", "Чай", "Кухня", "Бар", "Заготовки"];
const YIELD_MODES = new Set(["portions", "grams"]);
const UNITS = new Set(["grams", "milliliters", "pieces"]);
const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

const view = document.querySelector("#view");
const backButton = document.querySelector("#back-button");
const dataButton = document.querySelector("#data-button");
const fileInput = document.querySelector("#file-input");
const notice = document.querySelector("#notice");
const syncStatus = document.querySelector("#sync-status");

const state = {
  cards: [],
  searches: {},
  yields: {},
  syncState: "loading",
  hasLocalBackup: false,
  localExportedAt: null
};

const icons = {
  back: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>',
  chevron: '<svg class="chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>',
  folder: '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M2.8 6.2A2.2 2.2 0 0 1 5 4h4.2c.6 0 1.2.25 1.6.7l1.5 1.6H19a2.2 2.2 0 0 1 2.2 2.2v9.3a2.2 2.2 0 0 1-2.2 2.2H5a2.2 2.2 0 0 1-2.2-2.2Z"/></svg>',
  data: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 7h11m0 0-3-3m3 3-3 3M17 17H6m0 0 3 3m-3-3 3-3"/><circle cx="12" cy="12" r="10" stroke-width="1.5"/></svg>'
};

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function setNotice(message, isError = false) {
  notice.textContent = message;
  notice.classList.toggle("error", isError);
  notice.hidden = !message;
}

function clearNotice() {
  notice.hidden = true;
  notice.textContent = "";
}

function setSyncStatus(message) {
  syncStatus.textContent = message;
  syncStatus.hidden = !message;
}

function copyDate(value) {
  if (!value) return "дата неизвестна";
  return new Intl.DateTimeFormat("ru-RU", {
    day: "numeric", month: "long", year: "numeric", hour: "2-digit", minute: "2-digit"
  }).format(new Date(value));
}

function configureHeader(backHash, showData = true) {
  backButton.hidden = !backHash;
  backButton.dataset.target = backHash || "";
  dataButton.hidden = !showData;
}

function navigate(hash) {
  clearNotice();
  if (location.hash === hash) render();
  else location.hash = hash;
}

function pluralize(count, forms) {
  const lastTwo = count % 100;
  if (lastTwo >= 11 && lastTwo <= 14) return forms[2];
  const last = count % 10;
  if (last === 1) return forms[0];
  if (last >= 2 && last <= 4) return forms[1];
  return forms[2];
}

function yieldDescription(card) {
  if (card.yieldMode === "grams") return `${card.baseYield} г`;
  return `на ${card.baseYield} ${pluralize(card.baseYield, ["порцию", "порции", "порций"])}`;
}

function unitName(unit, ingredientName) {
  if (unit === "grams") return "г";
  if (unit === "milliliters") return "мл";
  return ingredientName.toLocaleLowerCase("ru").includes("шот") ? "шот" : "шт.";
}

function scaledAmount(card, ingredient, desiredYield) {
  if (card.baseYield <= 0) return 0;
  return Math.round(ingredient.amount * desiredYield / card.baseYield);
}

function scaledOutputWeight(card, desiredYield) {
  if (card.baseYield <= 0) return 0;
  return Math.round(card.outputWeight * desiredYield / card.baseYield);
}

function sortedCards() {
  return [...state.cards].sort((a, b) => Date.parse(b.modifiedAt) - Date.parse(a.modifiedAt));
}

function categoryBadge(category) {
  return element("span", "badge", category);
}

function chevron() {
  const wrapper = element("span");
  wrapper.innerHTML = icons.chevron;
  return wrapper.firstElementChild;
}

function folderIcon(large = false) {
  const wrapper = element("span", large ? "folder-illustration" : "folder-icon");
  wrapper.innerHTML = icons.folder;
  return wrapper;
}

function renderHome() {
  configureHeader(null, true);
  document.title = "Reskala — Техкарты";
  view.replaceChildren();

  if (state.cards.length === 0) {
    const page = element("section", "page empty-state");
    const isLoading = state.syncState === "loading";
    page.append(folderIcon(true));
    page.append(element("h1", "", isLoading ? "Загрузка техкарт…" : "Нет данных"));
    page.append(element("p", "", isLoading ? "Проверяем актуальную базу техкарт." : "Подключитесь к интернету и перезапустите приложение."));
    if (!isLoading) {
      const retryButton = element("button", "primary-button", "Повторить загрузку");
      retryButton.type = "button";
      retryButton.addEventListener("click", syncDatabase);
      page.append(retryButton);
    }
    const hint = element("div", "card install-hint");
    hint.append(element("strong", "", "Установка на iPhone"));
    hint.append(element("span", "", 'Safari → Поделиться → На экран «Домой»'));
    page.append(hint);
    view.append(page);
    return;
  }

  const page = element("section", "page");
  page.append(element("h1", "page-heading", "Техкарты"));
  const list = element("div", "stack");
  for (const category of CATEGORIES) {
    const count = state.cards.filter(card => card.category === category).length;
    const link = element("a", "card category-row");
    link.href = `#/category/${encodeURIComponent(category)}`;
    link.append(folderIcon());
    const content = element("span", "row-content");
    content.append(element("span", "row-title", category));
    content.append(element("span", "row-subtitle", `${count} ${pluralize(count, ["техкарта", "техкарты", "техкарт"])}`));
    link.append(content, chevron());
    list.append(link);
  }
  page.append(list);
  view.append(page);
}

function matchingCards(category, query) {
  const normalized = query.trim().toLocaleLowerCase("ru");
  return sortedCards().filter(card => {
    if (card.category !== category) return false;
    if (!normalized) return true;
    return card.name.toLocaleLowerCase("ru").includes(normalized) ||
      card.ingredients.some(ingredient => ingredient.name.toLocaleLowerCase("ru").includes(normalized));
  });
}

function renderCategory(category) {
  configureHeader("#", true);
  document.title = `${category} — Reskala`;
  view.replaceChildren();
  const page = element("section", "page");
  page.append(element("h1", "page-heading", category));

  const search = element("input", "search-field");
  search.type = "search";
  search.placeholder = "Название или ингредиент";
  search.setAttribute("aria-label", "Поиск техкарт");
  search.value = state.searches[category] || "";
  page.append(search);
  const results = element("div");
  page.append(results);

  function updateResults() {
    const cards = matchingCards(category, search.value);
    results.replaceChildren();
    if (cards.length === 0) {
      const empty = element("div", "empty-state");
      empty.append(element("h2", "", search.value.trim() ? "Ничего не найдено" : "В папке пока пусто"));
      empty.append(element("p", "", search.value.trim() ? "Попробуйте изменить запрос." : "В этой категории нет техкарт."));
      results.append(empty);
      return;
    }
    const list = element("div", "stack");
    for (const card of cards) {
      const link = element("a", "card tech-card-row");
      link.href = `#/card/${encodeURIComponent(card.id)}`;
      const content = element("span", "row-content");
      content.append(categoryBadge(card.category));
      content.append(element("span", "row-title", card.name));
      content.append(element("span", "row-subtitle", yieldDescription(card)));
      link.append(content, chevron());
      list.append(link);
    }
    results.append(list);
  }

  search.addEventListener("input", () => {
    state.searches[category] = search.value;
    updateResults();
  });
  updateResults();
  view.append(page);
}

function renderDetail(card) {
  configureHeader(`#/category/${encodeURIComponent(card.category)}`, true);
  document.title = `${card.name} — Reskala`;
  view.replaceChildren();
  const desiredYield = state.yields[card.id] ?? card.baseYield;
  state.yields[card.id] = desiredYield;
  const page = element("section", "page");
  page.append(categoryBadge(card.category));
  page.append(element("h1", "page-heading detail-heading", card.name));

  let bigYield;
  let yieldInput;
  let slider;
  const amountOutputs = new Map();
  let totalOutput;

  function updateCalculations() {
    const currentYield = state.yields[card.id];
    if (bigYield) bigYield.firstChild.textContent = String(currentYield);
    if (yieldInput && document.activeElement !== yieldInput) yieldInput.value = String(currentYield);
    for (const ingredient of card.ingredients) {
      const output = amountOutputs.get(ingredient.id);
      if (output) {
        const value = String(scaledAmount(card, ingredient, currentYield));
        if (output instanceof HTMLInputElement) output.value = value;
        else output.textContent = value;
      }
    }
    if (totalOutput) totalOutput.textContent = `${scaledOutputWeight(card, currentYield)} г`;
  }

  function setYield(value) {
    state.yields[card.id] = Math.min(MAXIMUM_YIELD, Math.max(1, Math.round(value)));
    if (slider) {
      slider.max = String(Math.min(MAXIMUM_YIELD, Math.max(100, card.baseYield * 3, state.yields[card.id])));
      slider.value = String(state.yields[card.id]);
    }
    updateCalculations();
  }

  if (card.yieldMode === "grams") {
    const yieldCard = element("section", "card yield-card");
    yieldCard.append(element("div", "yield-label", "Выход (граммов)"));
    bigYield = element("div", "yield-value");
    bigYield.append(document.createTextNode(String(desiredYield)), element("small", "", " г"));
    yieldCard.append(bigYield);
    const controls = element("div", "yield-controls");
    slider = element("input");
    slider.type = "range";
    slider.min = "1";
    slider.max = String(Math.min(MAXIMUM_YIELD, Math.max(100, card.baseYield * 3, desiredYield)));
    slider.step = "1";
    slider.value = String(desiredYield);
    slider.setAttribute("aria-label", "Выход (граммов)");
    yieldInput = element("input", "number-input");
    yieldInput.type = "text";
    yieldInput.inputMode = "numeric";
    yieldInput.autocomplete = "off";
    yieldInput.value = String(desiredYield);
    yieldInput.setAttribute("aria-label", "Выход в граммах");

    slider.addEventListener("input", () => setYield(Number(slider.value)));
    function applyYield() {
      const parsed = Number(yieldInput.value.trim());
      if (!Number.isFinite(parsed) || parsed <= 0) {
        yieldInput.value = String(state.yields[card.id]);
        return;
      }
      setYield(Math.trunc(parsed));
      yieldInput.value = String(state.yields[card.id]);
      yieldInput.blur();
    }
    yieldInput.addEventListener("blur", applyYield);
    yieldInput.addEventListener("keydown", event => {
      if (event.key === "Enter") {
        event.preventDefault();
        applyYield();
      }
    });
    controls.append(slider, yieldInput);
    yieldCard.append(controls);
    page.append(yieldCard);
  }

  page.append(element("h2", "section-heading", "Ингредиенты"));
  const ingredientsList = element("div", "stack");
  const sortedIngredients = [...card.ingredients].sort((a, b) => a.sortOrder - b.sortOrder);
  for (const ingredient of sortedIngredients) {
    const row = element("div", "card ingredient-row");
    row.append(element("span", "ingredient-name", ingredient.name));
    const amount = scaledAmount(card, ingredient, desiredYield);
    if (card.yieldMode === "grams") {
      const input = element("input", "number-input ingredient-input");
      input.type = "text";
      input.inputMode = "decimal";
      input.autocomplete = "off";
      input.value = String(amount);
      input.dataset.ingredientId = ingredient.id;
      input.setAttribute("aria-label", `${ingredient.name}: своё количество, ${unitName(ingredient.unit, ingredient.name)}`);
      amountOutputs.set(ingredient.id, input);
      function applyIngredient() {
        const enteredAmount = Number(input.value.trim().replace(",", "."));
        if (!Number.isFinite(enteredAmount) || enteredAmount <= 0 || ingredient.amount <= 0) {
          input.value = String(scaledAmount(card, ingredient, state.yields[card.id]));
          return;
        }
        const newYield = Math.round(card.baseYield * enteredAmount / ingredient.amount);
        setYield(newYield);
        input.blur();
      }
      input.addEventListener("blur", applyIngredient);
      input.addEventListener("keydown", event => {
        if (event.key === "Enter") {
          event.preventDefault();
          applyIngredient();
        }
      });
      row.append(input);
      row.append(element("span", "ingredient-unit", unitName(ingredient.unit, ingredient.name)));
    } else {
      const output = element("span", "ingredient-amount", `${amount} ${unitName(ingredient.unit, ingredient.name)}`);
      amountOutputs.set(ingredient.id, output);
      row.append(output);
    }
    ingredientsList.append(row);
  }
  page.append(ingredientsList);

  if (card.outputWeight > 0) {
    const total = element("div", "total-row");
    total.append(element("span", "", "Итого"));
    totalOutput = element("output", "", `${scaledOutputWeight(card, desiredYield)} г`);
    total.append(totalOutput);
    page.append(total);
  }

  const sortedSteps = [...card.preparationSteps].sort((a, b) => a.sortOrder - b.sortOrder);
  if (sortedSteps.length > 0) {
    page.append(element("h2", "section-heading", "Приготовление"));
    const stepsCard = element("ol", "card steps-card");
    stepsCard.style.listStyle = "none";
    stepsCard.style.margin = "0";
    for (const [index, step] of sortedSteps.entries()) {
      const item = element("li", "step");
      item.append(element("span", "step-number", String(index + 1)));
      item.append(element("p", "", step.text));
      stepsCard.append(item);
    }
    page.append(stepsCard);
  }
  view.append(page);
}

function renderData() {
  configureHeader("#", false);
  document.title = "Бэкап — Reskala";
  view.replaceChildren();
  const page = element("section", "page");
  page.append(element("h1", "page-heading", "Бэкап"));

  const exportCard = element("section", "card transfer-card");
  exportCard.append(element("h2", "", "Резервная копия"));
  exportCard.append(element("p", "", `Техкарт на устройстве: ${state.cards.length}. Экспорт сохраняет совместимый JSON формата schemaVersion 2.`));
  const exportButton = element("button", "primary-button", "Экспорт JSON");
  exportButton.type = "button";
  exportButton.addEventListener("click", exportBackup);
  exportCard.append(exportButton);

  const importCard = element("section", "card transfer-card");
  importCard.append(element("h2", "", "Импорт JSON"));
  importCard.append(element("p", "", "Импорт полностью заменяет текущую базу. Файл должен содержать все техкарты. При ошибке текущие данные не изменятся."));
  const importButton = element("button", "secondary-button", "Выбрать JSON-файл");
  importButton.type = "button";
  importButton.addEventListener("click", () => fileInput.click());
  importCard.append(importButton);
  page.append(exportCard, importCard);
  view.append(page);
}

function currentRoute() {
  const match = location.hash.match(/^#\/category\/(.+)$/);
  if (match) return { type: "category", value: decodeURIComponent(match[1]) };
  const cardMatch = location.hash.match(/^#\/card\/(.+)$/);
  if (cardMatch) return { type: "card", value: decodeURIComponent(cardMatch[1]) };
  if (location.hash === "#/data") return { type: "data" };
  return { type: "home" };
}

function render() {
  const route = currentRoute();
  if (route.type === "category" && CATEGORIES.includes(route.value)) {
    renderCategory(route.value);
    return;
  }
  if (route.type === "card") {
    const card = state.cards.find(item => item.id === route.value);
    if (card) {
      renderDetail(card);
      return;
    }
  }
  if (route.type === "data") {
    renderData();
    return;
  }
  renderHome();
}

function validationError(message) {
  return new Error(`Файл содержит некорректные данные техкарт: ${message}`);
}

function isRecord(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function isISODate(value) {
  return typeof value === "string" &&
    /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})$/.test(value) &&
    Number.isFinite(Date.parse(value));
}

function validateBackup(backup) {
  if (!isRecord(backup)) throw validationError("ожидался корневой объект.");
  if (backup.schemaVersion !== SCHEMA_VERSION) {
    throw new Error("Эта версия резервной копии не поддерживается. Нужна schemaVersion 2.");
  }
  if (!isISODate(backup.exportedAt)) throw validationError("поле exportedAt должно быть датой ISO-8601.");
  if (!Array.isArray(backup.techCards)) throw validationError("поле techCards должно быть массивом.");

  const cardIDs = new Set();
  const ingredientIDs = new Set();
  const stepIDs = new Set();
  const requiredCardFields = ["id", "name", "category", "yieldMode", "baseYield", "outputWeight", "modifiedAt", "ingredients", "preparationSteps"];

  for (const [index, card] of backup.techCards.entries()) {
    const path = `карта №${index + 1}`;
    if (!isRecord(card)) throw validationError(`${path} должна быть объектом.`);
    for (const field of requiredCardFields) {
      if (!(field in card)) throw validationError(`${path}: отсутствует поле ${field}.`);
    }
    if (typeof card.id !== "string" || !UUID_PATTERN.test(card.id)) throw validationError(`${path}: неверный UUID.`);
    if (cardIDs.has(card.id)) throw validationError(`${path}: дублируется id ${card.id}.`);
    cardIDs.add(card.id);
    if (typeof card.name !== "string" || !card.name.trim()) throw validationError(`${path}: пустое название.`);
    if (!CATEGORIES.includes(card.category)) throw validationError(`${path} «${card.name}»: неизвестная категория.`);
    if (!YIELD_MODES.has(card.yieldMode)) throw validationError(`${path} «${card.name}»: неверный yieldMode.`);
    if (!Number.isSafeInteger(card.baseYield) || card.baseYield <= 0) throw validationError(`${path} «${card.name}»: baseYield должен быть положительным целым.`);
    if (typeof card.outputWeight !== "number" || !Number.isFinite(card.outputWeight) || card.outputWeight < 0) throw validationError(`${path} «${card.name}»: неверный outputWeight.`);
    if (!isISODate(card.modifiedAt)) throw validationError(`${path} «${card.name}»: неверный modifiedAt.`);
    if (!Array.isArray(card.ingredients) || !Array.isArray(card.preparationSteps)) throw validationError(`${path} «${card.name}»: ингредиенты и шаги должны быть массивами.`);

    for (const [ingredientIndex, ingredient] of card.ingredients.entries()) {
      const ingredientPath = `${path} «${card.name}», ингредиент №${ingredientIndex + 1}`;
      if (!isRecord(ingredient)) throw validationError(`${ingredientPath} должен быть объектом.`);
      for (const field of ["id", "name", "amount", "unit", "sortOrder"]) {
        if (!(field in ingredient)) throw validationError(`${ingredientPath}: отсутствует поле ${field}.`);
      }
      if (typeof ingredient.id !== "string" || !UUID_PATTERN.test(ingredient.id)) throw validationError(`${ingredientPath}: неверный UUID.`);
      if (ingredientIDs.has(ingredient.id)) throw validationError(`${ingredientPath}: дублируется id ${ingredient.id}.`);
      ingredientIDs.add(ingredient.id);
      if (typeof ingredient.name !== "string" || !ingredient.name.trim()) throw validationError(`${ingredientPath}: пустое название.`);
      if (typeof ingredient.amount !== "number" || !Number.isFinite(ingredient.amount) || ingredient.amount <= 0) throw validationError(`${ingredientPath}: amount должен быть положительным числом.`);
      if (!UNITS.has(ingredient.unit)) throw validationError(`${ingredientPath}: неверная единица измерения.`);
      if (!Number.isSafeInteger(ingredient.sortOrder)) throw validationError(`${ingredientPath}: sortOrder должен быть целым.`);
    }

    for (const [stepIndex, step] of card.preparationSteps.entries()) {
      const stepPath = `${path} «${card.name}», шаг №${stepIndex + 1}`;
      if (!isRecord(step)) throw validationError(`${stepPath} должен быть объектом.`);
      for (const field of ["id", "text", "sortOrder"]) {
        if (!(field in step)) throw validationError(`${stepPath}: отсутствует поле ${field}.`);
      }
      if (typeof step.id !== "string" || !UUID_PATTERN.test(step.id)) throw validationError(`${stepPath}: неверный UUID.`);
      if (stepIDs.has(step.id)) throw validationError(`${stepPath}: дублируется id ${step.id}.`);
      stepIDs.add(step.id);
      if (typeof step.text !== "string" || !step.text.trim()) throw validationError(`${stepPath}: пустой текст.`);
      if (!Number.isSafeInteger(step.sortOrder)) throw validationError(`${stepPath}: sortOrder должен быть целым.`);
    }
  }
  return backup;
}

function saveBackup(backup) {
  const serialized = JSON.stringify(backup);
  localStorage.setItem(STORAGE_KEY, serialized);
  state.cards = backup.techCards;
  state.yields = {};
  state.hasLocalBackup = true;
  state.localExportedAt = backup.exportedAt;
}

function loadBackup() {
  let serialized;
  try {
    serialized = localStorage.getItem(STORAGE_KEY);
  } catch {
    setNotice("Не удалось прочитать локальное хранилище браузера.", true);
    return;
  }
  if (serialized === null) return;
  try {
    const backup = validateBackup(JSON.parse(serialized));
    state.cards = backup.techCards;
    state.hasLocalBackup = true;
    state.localExportedAt = backup.exportedAt;
  } catch {
    setNotice("Локальная база повреждена. Импортируйте резервную копию, чтобы заменить её.", true);
  }
}

async function importFile(file) {
  if (!file) return;
  try {
    let parsed;
    try {
      parsed = JSON.parse(await file.text());
    } catch {
      throw new Error("Не удалось разобрать JSON. Проверьте синтаксис файла.");
    }
    const backup = validateBackup(parsed);
    try {
      saveBackup(backup);
    } catch {
      throw new Error("Не удалось сохранить базу в localStorage. Текущие данные не изменены.");
    }
    location.hash = "";
    state.syncState = "updated";
    setSyncStatus("Обновлено");
    render();
    setNotice(`Импортировано ${backup.techCards.length} ${pluralize(backup.techCards.length, ["техкарта", "техкарты", "техкарт"])}. База полностью заменена.`);
  } catch (error) {
    setNotice(`Ошибка импорта. ${error.message}`, true);
  } finally {
    fileInput.value = "";
  }
}

function exportBackup() {
  try {
    const backup = {
      exportedAt: new Date().toISOString().replace(/\.\d{3}Z$/, "Z"),
      schemaVersion: SCHEMA_VERSION,
      techCards: sortedCards()
    };
    const blob = new Blob([JSON.stringify(backup, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = element("a");
    link.href = url;
    link.download = "Reskala-backup.json";
    document.body.append(link);
    link.click();
    link.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
    setNotice("Экспорт завершён: Reskala-backup.json.");
  } catch (error) {
    setNotice(`Ошибка экспорта. ${error.message}`, true);
  }
}

backButton.innerHTML = icons.back;
dataButton.innerHTML = icons.data;
backButton.addEventListener("click", () => navigate(backButton.dataset.target || "#"));
dataButton.addEventListener("click", () => navigate("#/data"));
fileInput.addEventListener("change", () => importFile(fileInput.files[0]));
window.addEventListener("hashchange", render);

loadBackup();
render();

async function syncDatabase() {
  state.syncState = "loading";
  setSyncStatus("Проверка обновлений…");
  render();
  try {
    const response = await fetch(`data/techcards.json?v=${Date.now()}`, { cache: "no-store" });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const serverBackup = validateBackup(await response.json());
    const serverTime = Date.parse(serverBackup.exportedAt);
    const localTime = state.hasLocalBackup ? Date.parse(state.localExportedAt) : -Infinity;
    if (!state.hasLocalBackup || serverTime > localTime) saveBackup(serverBackup);
    state.syncState = "updated";
    setSyncStatus("Обновлено");
  } catch {
    state.syncState = "offline";
    setSyncStatus(state.hasLocalBackup ? `Офлайн: копия от ${copyDate(state.localExportedAt)}` : "Офлайн: локальной копии нет");
  }
  render();
}

syncDatabase();

if ("serviceWorker" in navigator && (location.protocol === "https:" || location.protocol === "http:")) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("./sw.js").catch(() => {
      // Local file mode and browsers without service-worker permission remain functional.
    });
  });
}
