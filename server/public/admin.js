(() => {
  const tokenKey = '9090-admin-token';
  const notice = document.getElementById('notice');
  const loginPanel = document.getElementById('login-panel');
  const dashboard = document.getElementById('dashboard');
  const loginForm = document.getElementById('login-form');
  const serverForm = document.getElementById('server-form');
  const list = document.getElementById('server-list');
  const engine = serverForm.elements.engine;
  const protocol = document.getElementById('protocol');
  const countryForm = document.getElementById('country-form');
  const countryList = document.getElementById('country-list');
  const countrySelect = document.getElementById('server-country');
  let token = sessionStorage.getItem(tokenKey) || '';
  let servers = [];
  let countries = [];
  let editingCountryCode = '';
  const announcementForm = document.getElementById('announcement-form');
  const announcementList = document.getElementById('announcement-list');
  const bannerForm = document.getElementById('banner-form');
  const bannerList = document.getElementById('banner-list');
  const videoAdsForm = document.getElementById('video-ads-form');
  let announcements = [];
  let banners = [];
  let selectedCountryCode = '';

  function updateStats() {
    const put = (id, value) => { const node = document.getElementById(id); if (node) node.textContent = String(value); };
    put('stat-countries', countries.length);
    put('stat-servers', servers.length);
    put('stat-enabled', servers.filter((item) => item.enabled).length);
    put('stat-announcements', announcements.filter((item) => item.enabled).length);
    put('stat-banners', banners.filter((item) => item.enabled).length);
  }

  function renderManagedItems(items, container, kind) {
    container.replaceChildren();
    if (!items.length) {
      const empty = document.createElement('p');
      empty.className = 'hint';
      empty.textContent = kind === 'announcement' ? 'هنوز پیامی ثبت نشده است.' : 'هنوز بنری ثبت نشده است.';
      container.append(empty);
      return;
    }
    for (const item of items) {
      const card = document.createElement('article');
      card.className = 'content-card';
      const details = document.createElement('div');
      const heading = document.createElement('strong');
      heading.textContent = kind === 'announcement' ? item.message : item.title;
      const meta = document.createElement('small');
      meta.textContent = item.enabled ? 'فعال' : 'غیرفعال';
      details.append(heading, meta);
      if (kind === 'banner') {
        const image = document.createElement('a');
        image.href = item.imageUrl;
        image.target = '_blank';
        image.rel = 'noopener noreferrer';
        image.textContent = 'مشاهده تصویر بنر';
        details.append(image);
      }
      const actions = document.createElement('div');
      actions.className = 'server-actions';
      const edit = document.createElement('button');
      edit.className = 'secondary';
      edit.textContent = 'ویرایش';
      edit.addEventListener('click', () => {
        const form = kind === 'announcement' ? announcementForm : bannerForm;
        form.elements.id.value = item.id;
        if (kind === 'announcement') form.elements.message.value = item.message;
        else {
          form.elements.title.value = item.title;
          form.elements.imageUrl.value = item.imageUrl;
          form.elements.targetUrl.value = item.targetUrl || '';
        }
        form.elements.enabled.checked = item.enabled;
        form.querySelector('button[type="submit"]').textContent = 'ذخیره تغییرات';
        document.getElementById(kind === 'announcement' ? 'cancel-announcement-edit' : 'cancel-banner-edit').classList.remove('hidden');
        form.scrollIntoView({behavior:'smooth',block:'start'});
      });
      const remove = document.createElement('button');
      remove.className = 'danger';
      remove.textContent = 'حذف';
      remove.addEventListener('click', async () => {
        if (!window.confirm(kind === 'announcement' ? 'این پیام حذف شود؟' : 'این بنر حذف شود؟')) return;
        try {
          await request(`/api/admin/${kind === 'announcement' ? 'announcements' : 'banners'}/${encodeURIComponent(item.id)}`, {method:'DELETE'});
          await (kind === 'announcement' ? loadAnnouncements() : loadBanners());
          message(kind === 'announcement' ? 'پیام حذف شد.' : 'بنر حذف شد.');
        } catch (error) { message(error.message, true); }
      });
      actions.append(edit, remove);
      card.append(details, actions);
      container.append(card);
    }
  }

  async function loadAnnouncements() {
    announcements = await request('/api/admin/announcements');
    renderManagedItems(announcements, announcementList, 'announcement');
    updateStats();
  }
  async function loadBanners() {
    banners = await request('/api/admin/banners');
    renderManagedItems(banners, bannerList, 'banner');
    updateStats();
  }
  async function loadVideoAds() {
    const slots = await request('/api/admin/video-ads');
    const before = slots.find((item) => item.slot === 'before_connect') || {};
    const after = slots.find((item) => item.slot === 'after_connect') || {};
    videoAdsForm.elements.beforeUnitId.value = before.adUnitId || '';
    videoAdsForm.elements.beforeEnabled.checked = Boolean(before.enabled);
    videoAdsForm.elements.afterUnitId.value = after.adUnitId || '';
    videoAdsForm.elements.afterEnabled.checked = Boolean(after.enabled);
  }
  function resetManagedForm(form, kind) {
    form.reset();
    form.elements.id.value = '';
    form.elements.enabled.checked = true;
    form.querySelector('button[type="submit"]').textContent = kind === 'announcement' ? 'افزودن پیام' : 'ذخیره بنر';
    document.getElementById(kind === 'announcement' ? 'cancel-announcement-edit' : 'cancel-banner-edit').classList.add('hidden');
  }

  function countryFlag(code) {
    return [...String(code || '').toUpperCase()].map((char) =>
      String.fromCodePoint(127397 + char.charCodeAt(0))).join('');
  }

  function renderCountryOptions(selected = '') {
    countrySelect.replaceChildren();
    for (const country of countries) {
      const option = document.createElement('option');
      option.value = country.countryCode;
      option.textContent = `${countryFlag(country.countryCode)} ${country.name} (${country.countryCode})`;
      countrySelect.append(option);
    }
    if (selected && countries.some((country) => country.countryCode === selected)) countrySelect.value = selected;
    if (!countries.length) {
      const option = document.createElement('option');
      option.value = '';
      option.textContent = 'ابتدا کشور اضافه کنید';
      countrySelect.append(option);
    }
  }

  function resetCountryForm() {
    countryForm.reset();
    countryForm.elements.enabled.checked = true;
    editingCountryCode = '';
    countryForm.elements.countryCode.disabled = false;
    countryForm.querySelector('button[type="submit"]').textContent = 'افزودن کشور';
    document.getElementById('cancel-country-edit').classList.add('hidden');
  }

  function editCountry(country) {
    editingCountryCode = country.countryCode;
    countryForm.elements.countryCode.value = country.countryCode;
    countryForm.elements.countryCode.disabled = true;
    countryForm.elements.name.value = country.name;
    countryForm.elements.enabled.checked = country.enabled;
    countryForm.querySelector('button[type="submit"]').textContent = 'ذخیره تغییرات';
    document.getElementById('cancel-country-edit').classList.remove('hidden');
    countryForm.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  function renderCountries() {
    countryList.replaceChildren();
    renderCountryOptions(serverForm.elements.countryCode.value);
    const all = document.createElement('button');
    all.type = 'button';
    all.className = selectedCountryCode ? 'secondary' : 'country-filter active';
    all.textContent = 'نمایش همهٔ موقعیت‌ها';
    all.addEventListener('click', () => { selectedCountryCode = ''; renderCountries(); renderServers(); });
    countryList.append(all);
    if (!countries.length) {
      const empty = document.createElement('p');
      empty.className = 'hint';
      empty.textContent = 'فهرست کشورها هنوز آماده نشده است.';
      countryList.append(empty);
      updateStats();
      return;
    }
    for (const country of countries) {
      const card = document.createElement('button');
      card.type = 'button';
      card.className = 'country-card country-filter' + (selectedCountryCode === country.countryCode ? ' active' : '');
      const flag = document.createElement('span');
      flag.className = 'country-flag';
      flag.textContent = countryFlag(country.countryCode);
      const info = document.createElement('span');
      info.className = 'country-info';
      const name = document.createElement('strong');
      name.textContent = country.name;
      const count = document.createElement('small');
      count.textContent = `${country.serverCount} موقعیت · ${country.enabled ? 'فعال' : 'غیرفعال'}`;
      info.append(name, count);
      card.append(flag, info);
      card.addEventListener('click', () => {
        selectedCountryCode = selectedCountryCode === country.countryCode ? '' : country.countryCode;
        renderCountries();
        renderServers();
      });
      countryList.append(card);
    }
    updateStats();
  }

  async function loadCountries() {
    countries = await request('/api/admin/countries');
    renderCountries();
  }

  function setupAccordion() {
    const panels = [...dashboard.querySelectorAll('[data-accordion]')];
    function closeAll(except = '') {
      for (const panel of panels) {
        if (panel.dataset.accordion === except) continue;
        const content = panel.querySelector('.accordion-content');
        const toggle = panel.querySelector('.accordion-toggle');
        content.hidden = true;
        toggle.setAttribute('aria-expanded', 'false');
        panel.classList.remove('is-open');
      }
    }
    for (const panel of panels) {
      const toggle = panel.querySelector('.accordion-toggle');
      const content = panel.querySelector('.accordion-content');
      toggle.addEventListener('click', () => {
        const willOpen = content.hidden;
        closeAll(panel.dataset.accordion);
        content.hidden = !willOpen;
        toggle.setAttribute('aria-expanded', String(willOpen));
        panel.classList.toggle('is-open', willOpen);
        if (willOpen) content.scrollTop = 0;
      });
    }
  }

  function message(text, isError = false) {
    notice.textContent = text;
    notice.classList.toggle('error', isError);
  }

  function showDashboard() {
    loginPanel.classList.toggle('hidden', Boolean(token));
    dashboard.classList.toggle('hidden', !token);
  }

  async function request(url, options = {}) {
    const headers = new Headers(options.headers || {});
    if (token) headers.set('Authorization', `Bearer ${token}`);
    if (options.body) headers.set('Content-Type', 'application/json');
    const response = await fetch(url, { ...options, headers, cache: 'no-store' });
    if (response.status === 401 && url !== '/api/admin/login') {
      token = '';
      sessionStorage.removeItem(tokenKey);
      showDashboard();
    }
    const payload = response.status === 204 ? null : await response.json().catch(() => null);
    if (!response.ok) throw new Error(payload?.error || `درخواست ناموفق بود (${response.status})`);
    return payload;
  }

  function updateProtocols() {
    const options = engine.value === 'wireguard'
      ? [['wireguard', 'WireGuard']]
      : [['vless', 'VLESS'], ['vmess', 'VMess'], ['trojan', 'Trojan'],
        ['shadowsocks', 'Shadowsocks'], ['socks', 'SOCKS'], ['hysteria', 'Hysteria'],
        ['hysteria2', 'Hysteria2'], ['xray-json', 'Xray JSON']];
    const previous = protocol.value;
    protocol.replaceChildren(...options.map(([value, label]) => {
      const option = document.createElement('option');
      option.value = value;
      option.textContent = label;
      return option;
    }));
    if (options.some(([value]) => value === previous)) protocol.value = previous;
  }

  function resetForm() {
    serverForm.reset();
    serverForm.elements.id.value = '';
    serverForm.elements.enabled.checked = true;
    document.getElementById('form-title').textContent = 'افزودن سرور';
    document.getElementById('cancel-edit').classList.add('hidden');
    updateProtocols();
  }

  function editServer(server) {
    serverForm.elements.id.value = server.id;
    serverForm.elements.name.value = server.name;
    serverForm.elements.countryCode.value = server.countryCode;
    serverForm.elements.accessType.value = server.accessType || 'free';
    engine.value = server.engine;
    updateProtocols();
    protocol.value = server.protocol;
    serverForm.elements.config.value = server.config;
    serverForm.elements.enabled.checked = server.enabled;
    document.getElementById('form-title').textContent = 'ویرایش سرور';
    document.getElementById('cancel-edit').classList.remove('hidden');
    serverForm.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  function renderServers() {
    list.replaceChildren();
    const visibleServers = selectedCountryCode ? servers.filter((item) => item.countryCode === selectedCountryCode) : servers;
    if (visibleServers.length === 0) {
      const empty = document.createElement('p');
      empty.className = 'hint';
      empty.textContent = selectedCountryCode ? 'برای این کشور هنوز موقعیتی ثبت نشده است.' : 'هنوز موقعیتی ثبت نشده است.';
      list.append(empty);
      return;
    }
    for (const server of visibleServers) {
      const card = document.createElement('article');
      card.className = 'server-card';
      const head = document.createElement('div');
      head.className = 'server-head';
      const title = document.createElement('h3');
      title.textContent = server.name;
      const actions = document.createElement('div');
      actions.className = 'server-actions';
      const edit = document.createElement('button');
      edit.className = 'secondary';
      edit.textContent = 'ویرایش';
      edit.addEventListener('click', () => editServer(server));
      const remove = document.createElement('button');
      remove.className = 'danger';
      remove.textContent = 'حذف';
      remove.addEventListener('click', async () => {
        if (!window.confirm(`سرور «${server.name}» حذف شود؟`)) return;
        try {
          await request(`/api/admin/servers/${encodeURIComponent(server.id)}`, { method: 'DELETE' });
          await loadServers();
          message('سرور حذف شد.');
        } catch (error) {
          message(error.message, true);
        }
      });
      actions.append(edit, remove);
      head.append(title, actions);
      const meta = document.createElement('p');
      meta.className = 'meta';
      const country = countries.find((item) => item.countryCode === server.countryCode);
      meta.textContent = `${country ? countryFlag(country.countryCode) + ' ' + country.name + ' · ' : ''}${server.countryCode} · ${server.engine} · ${server.protocol} · ${server.accessType === 'premium' ? 'اشتراکی' : 'رایگان'} · ${server.enabled ? 'فعال' : 'غیرفعال'}`;
      card.append(head, meta);
      list.append(card);
    }
  }

  async function loadServers() {
    servers = await request('/api/admin/servers');
    renderServers();
    updateStats();
  }

  loginForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = loginForm.querySelector('button');
    button.disabled = true;
    try {
      const result = await request('/api/admin/login', {
        method: 'POST',
        body: JSON.stringify({
          username: loginForm.elements.username.value,
          password: loginForm.elements.password.value,
        }),
      });
      token = result.token;
      sessionStorage.setItem(tokenKey, token);
      loginForm.reset();
      showDashboard();
      await loadCountries();
      await loadServers();
      await loadAnnouncements();
      await loadBanners();
      await loadVideoAds();
      message('وارد شدید.');
    } catch (error) {
      message(error.message, true);
    } finally {
      button.disabled = false;
    }
  });

  serverForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = serverForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const id = serverForm.elements.id.value;
    const payload = {
      name: serverForm.elements.name.value,
      countryCode: serverForm.elements.countryCode.value,
      engine: engine.value,
      protocol: protocol.value,
      accessType: serverForm.elements.accessType.value,
      config: serverForm.elements.config.value,
      enabled: serverForm.elements.enabled.checked,
    };
    try {
      await request(id ? `/api/admin/servers/${encodeURIComponent(id)}` : '/api/admin/servers', {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(payload),
      });
      resetForm();
      await loadServers();
      message('سرور به‌صورت امن ذخیره شد.');
    } catch (error) {
      message(error.message, true);
    } finally {
      button.disabled = false;
    }
  });

  countryForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = countryForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const code = countryForm.elements.countryCode.value.trim().toUpperCase();
    const payload = { name: countryForm.elements.name.value.trim(), enabled: countryForm.elements.enabled.checked };
    try {
      await request(editingCountryCode
        ? `/api/admin/countries/${encodeURIComponent(editingCountryCode)}`
        : '/api/admin/countries', {
        method: editingCountryCode ? 'PUT' : 'POST',
        body: JSON.stringify({ ...payload, countryCode: code }),
      });
      const wasEditing = Boolean(editingCountryCode);
      resetCountryForm();
      await loadCountries();
      await loadServers();
      message(wasEditing ? 'اطلاعات کشور بروزرسانی شد.' : 'کشور اضافه شد.');
    } catch (error) { message(error.message, true); }
    finally { button.disabled = false; }
  });

  document.getElementById('cancel-country-edit').addEventListener('click', resetCountryForm);
  announcementForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = announcementForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const id = announcementForm.elements.id.value;
    const payload = {message:announcementForm.elements.message.value.trim(), enabled:announcementForm.elements.enabled.checked};
    try {
      await request(id ? `/api/admin/announcements/${encodeURIComponent(id)}` : '/api/admin/announcements', {
        method:id ? 'PUT' : 'POST', body:JSON.stringify(payload),
      });
      resetManagedForm(announcementForm, 'announcement');
      await loadAnnouncements();
      message(id ? 'پیام بروزرسانی شد.' : 'پیام اضافه شد.');
    } catch (error) { message(error.message, true); }
    finally { button.disabled = false; }
  });
  videoAdsForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = videoAdsForm.querySelector('button[type="submit"]');
    button.disabled = true;
    try {
      await request('/api/admin/video-ads', {
        method: 'PUT',
        body: JSON.stringify({
          beforeUnitId: videoAdsForm.elements.beforeUnitId.value.trim(),
          beforeEnabled: videoAdsForm.elements.beforeEnabled.checked,
          afterUnitId: videoAdsForm.elements.afterUnitId.value.trim(),
          afterEnabled: videoAdsForm.elements.afterEnabled.checked,
        }),
      });
      await loadVideoAds();
      message('تنظیمات تبلیغات ویدیویی ذخیره شد.');
    } catch (error) { message(error.message, true); }
    finally { button.disabled = false; }
  });
  bannerForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = bannerForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const id = bannerForm.elements.id.value;
    const payload = {
      title:bannerForm.elements.title.value.trim(),
      imageUrl:bannerForm.elements.imageUrl.value.trim(),
      targetUrl:bannerForm.elements.targetUrl.value.trim(),
      enabled:bannerForm.elements.enabled.checked,
    };
    try {
      await request(id ? `/api/admin/banners/${encodeURIComponent(id)}` : '/api/admin/banners', {
        method:id ? 'PUT' : 'POST', body:JSON.stringify(payload),
      });
      resetManagedForm(bannerForm, 'banner');
      await loadBanners();
      message(id ? 'بنر بروزرسانی شد.' : 'بنر ذخیره شد.');
    } catch (error) { message(error.message, true); }
    finally { button.disabled = false; }
  });
  document.getElementById('cancel-announcement-edit').addEventListener('click', () => resetManagedForm(announcementForm, 'announcement'));
  document.getElementById('cancel-banner-edit').addEventListener('click', () => resetManagedForm(bannerForm, 'banner'));
  document.getElementById('refresh-announcements').addEventListener('click', () => loadAnnouncements().then(() => message('پیام‌ها بروزرسانی شدند.')).catch((error) => message(error.message, true)));
  document.getElementById('refresh-banner').addEventListener('click', () => loadBanners().then(() => message('بنر بروزرسانی شد.')).catch((error) => message(error.message, true)));
  document.getElementById('refresh-countries').addEventListener('click', () =>
    loadCountries().then(() => message('فهرست کشورها بروزرسانی شد.')).catch((error) => message(error.message, true)));
  document.getElementById('cancel-edit').addEventListener('click', resetForm);
  document.getElementById('logout').addEventListener('click', () => {
    token = '';
    servers = [];
    sessionStorage.removeItem(tokenKey);
    showDashboard();
    renderServers();
    updateStats();
    message('از پنل خارج شدید.');
  });
  engine.addEventListener('change', updateProtocols);
  updateProtocols();
  setupAccordion();
  showDashboard();
  if (token) loadCountries().then(() => Promise.all([loadServers(), loadAnnouncements(), loadBanners(), loadVideoAds()])).catch((error) => message(error.message, true));
})();
