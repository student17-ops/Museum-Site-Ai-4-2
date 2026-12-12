/* Software and Computer Museum — перемикач мови, меню та форма запису */
(function () {
  'use strict';

  /* ---------- Переклади ----------
     Українські тексти беруться з HTML під час завантаження,
     тут зберігаються лише англійські та повідомлення форми. */
  var EN = {
    skip: 'Skip to content',
    menu: 'Menu',
    navLabel: 'Main navigation',
    navTours: 'Tours',
    navExhibits: 'Exhibits',
    navCourses: 'Courses',
    navContacts: 'Contacts',
    ctaSignup: 'Sign up',
    heroSlogan: 'Get close to the machines that changed the world — from the first personal computers to today.',
    openLabel: 'Opening hours',
    openLine1: 'The museum is open:',
    openLine2: 'Tuesday–Saturday, 10:00–18:00,',
    openLine3: 'free admission',
    toursLead: 'Choose the format that suits you: a short overview walk, an evening of nostalgia or a lesson for the whole class.',
    placeholderNote: 'Texts, photos, prices and schedule are temporary and will be replaced.',
    duration: 'Duration',
    forWhom: 'For',
    price: 'Price',
    lessons: 'Lessons',
    tour1Title: 'From Vacuum Tube to Microchip',
    tour1Dur: '60 minutes',
    tour1Who: 'Everyone aged 10+',
    tour1Price: 'UAH 150',
    tour2Title: 'Computers of Our Childhood',
    tour2Dur: '90 minutes',
    tour2Who: 'Adults and families',
    tour2Price: 'UAH 200',
    tour3Title: 'School Group Tour',
    tour3Dur: '75 minutes',
    tour3Who: 'Classes of up to 25 pupils with a teacher',
    tour3Price: 'UAH 2,500 per group',
    exhibitsLead: 'A few of the more than one hundred items in our collection. You can see most of them up close on a tour.',
    photoTemp: 'temporary photo',
    ex1Title: 'Personal computer',
    ex1Text: 'One of the first home computers in our collection. It still powers on and loads programs from a floppy disk.',
    ex1Alt: 'Illustration: personal computer',
    ex2Title: '5.25-inch floppy disk',
    ex2Text: 'A flexible disk that held less than a single modern photo. Whole programs were once stored on it.',
    ex2Alt: 'Illustration: floppy disk',
    ex3Title: 'Early graphical OS',
    ex3Text: 'Windows, icons and a mouse instead of a screen full of text. This is where the computer as we know it began.',
    ex3Alt: 'Illustration: windows of a graphical OS',
    ex4Title: '90s game console',
    ex4Text: 'A console you plugged into the TV. In our hall you can play a few classic games on it.',
    ex4Alt: 'Illustration: game controller',
    ex5Title: 'Dot matrix printer',
    ex5Text: 'It printed with dots, loudly and diligently. Anyone who worked in a 90s office remembers its sound.',
    ex5Alt: 'Illustration: dot matrix printer',
    ex6Title: 'Modem',
    ex6Text: 'A device that connected a computer to the internet over a phone line. Come and hear its famous “connection song”.',
    ex6Alt: 'Illustration: modem',
    showMore: 'Show more',
    coursesLead: 'Small groups, a calm pace and hands-on practice in every lesson. No prior knowledge needed.',
    course1Title: 'Computers Without Fear',
    course1Les: '8 lessons, 90 minutes each',
    course1Who: 'Adults who are just starting',
    course1Price: 'UAH 1,600 per course',
    course2Title: 'My First Game in Python',
    course2Les: '10 lessons, 60 minutes each',
    course2Who: 'Pupils aged 10–15',
    course2Price: 'UAH 2,400 per course',
    course3Title: 'Digital Safety for the Whole Family',
    course3Les: '4 lessons, 90 minutes each',
    course3Who: 'Parents together with children',
    course3Price: 'UAH 900 per family',
    formTitle: 'Sign up for a tour or course',
    formIntro: 'Leave your details — we will call you, confirm the date and answer your questions.',
    fDirection: 'Tour or course',
    fChoose: 'Choose a tour or course',
    fName: 'Name',
    fPhone: 'Phone',
    fPhoneHint: 'Format: +380 and 9 digits, e.g. +380 67 123 45 67',
    fSubmit: 'Send',
    fSuccess: 'Thank you! We will call you shortly.',
    fAgain: 'Send another request',
    cAddress: 'Address',
    cAddressVal: '1 Muzeina St, Kyiv (temporary address)',
    cHours: 'Opening hours',
    cHoursVal: 'Tue–Sun: 10:00–18:00, closed on Mondays',
    cHoursShort: 'Tue–Sun 10:00–18:00',
    cPhone: 'Phone',
    cRoute: 'Get directions',
    mapTitle: 'Map: museum location'
  };

  var MSG = {
    uk: {
      title: 'Software and Computer Museum — Екскурсії, експонати й курси',
      errDirection: 'Будь ласка, оберіть екскурсію або курс.',
      errName: 'Будь ласка, вкажіть Ваше ім\'я.',
      errPhoneEmpty: 'Будь ласка, вкажіть номер телефону.',
      errPhone: 'Перевірте номер: потрібно +380 і 9 цифр.',
      sending: 'Надсилаємо…'
    },
    en: {
      title: 'Software and Computer Museum — Tours, Exhibits and Courses',
      errDirection: 'Please choose a tour or course.',
      errName: 'Please enter your name.',
      errPhoneEmpty: 'Please enter your phone number.',
      errPhone: 'Please check the number: +380 and 9 digits.',
      sending: 'Sending…'
    }
  };

  var UK = {};
  var currentLang = 'uk';

  function storageGet(key) {
    try { return window.localStorage.getItem(key); } catch (e) { return null; }
  }
  function storageSet(key, value) {
    try { window.localStorage.setItem(key, value); } catch (e) { /* немає доступу — не страшно */ }
  }

  // Зберегти українські тексти з розмітки
  document.querySelectorAll('[data-i18n]').forEach(function (el) {
    var key = el.getAttribute('data-i18n');
    if (!(key in UK)) UK[key] = el.textContent;
  });
  document.querySelectorAll('[data-i18n-attr]').forEach(function (el) {
    var parts = el.getAttribute('data-i18n-attr').split(':');
    if (!(parts[1] in UK)) UK[parts[1]] = el.getAttribute(parts[0]);
  });

  function t(key) {
    var dict = currentLang === 'en' ? EN : UK;
    return dict[key] != null ? dict[key] : UK[key];
  }

  function setLang(lang) {
    currentLang = lang === 'en' ? 'en' : 'uk';
    document.documentElement.lang = currentLang;
    document.title = MSG[currentLang].title;

    document.querySelectorAll('[data-i18n]').forEach(function (el) {
      el.textContent = t(el.getAttribute('data-i18n'));
    });
    document.querySelectorAll('[data-i18n-attr]').forEach(function (el) {
      var parts = el.getAttribute('data-i18n-attr').split(':');
      el.setAttribute(parts[0], t(parts[1]));
    });
    document.querySelectorAll('[data-lang]').forEach(function (btn) {
      btn.setAttribute('aria-pressed', String(btn.getAttribute('data-lang') === currentLang));
    });

    // Оновити видимі повідомлення про помилки новою мовою
    Object.keys(shownErrors).forEach(function (field) {
      if (shownErrors[field]) showError(field, shownErrors[field]);
    });
    storageSet('scm-lang', currentLang);
  }

  document.querySelectorAll('[data-lang]').forEach(function (btn) {
    btn.addEventListener('click', function () { setLang(btn.getAttribute('data-lang')); });
  });

  /* ---------- Меню на смартфоні ---------- */
  var menuToggle = document.querySelector('.menu-toggle');
  var nav = document.getElementById('main-nav');

  function closeMenu() {
    menuToggle.setAttribute('aria-expanded', 'false');
    nav.classList.remove('is-open');
  }
  menuToggle.addEventListener('click', function () {
    var open = menuToggle.getAttribute('aria-expanded') === 'true';
    menuToggle.setAttribute('aria-expanded', String(!open));
    nav.classList.toggle('is-open', !open);
  });
  nav.addEventListener('click', function (e) {
    if (e.target.closest('a')) closeMenu();
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') closeMenu();
  });

  /* ---------- Кнопки «Записатися» з автозаповненням ---------- */
  var form = document.getElementById('signup-form');
  var success = document.getElementById('form-success');
  var directionEl = document.getElementById('direction');
  var nameEl = document.getElementById('name');
  var phoneEl = document.getElementById('phone');
  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  document.querySelectorAll('[data-direction]').forEach(function (btn) {
    btn.addEventListener('click', function (e) {
      e.preventDefault();
      if (!success.hidden) resetForm();
      directionEl.value = btn.getAttribute('data-direction');
      clearError('direction');
      document.getElementById('signup').scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth', block: 'start' });
      // Фокус на наступне поле — щоб одразу ввести ім'я
      window.setTimeout(function () { nameEl.focus({ preventScroll: true }); }, reduceMotion ? 0 : 600);
      if (history.replaceState) history.replaceState(null, '', '#signup');
    });
  });

  /* ---------- Перевірка та відправлення форми ---------- */
  var shownErrors = {};

  function showError(field, msgKey) {
    shownErrors[field] = msgKey;
    var input = document.getElementById(field);
    input.setAttribute('aria-invalid', 'true');
    input.closest('.field').classList.add('has-error');
    document.getElementById(field + '-error').textContent = MSG[currentLang][msgKey];
  }
  function clearError(field) {
    shownErrors[field] = null;
    var input = document.getElementById(field);
    input.removeAttribute('aria-invalid');
    input.closest('.field').classList.remove('has-error');
    document.getElementById(field + '-error').textContent = '';
  }

  function normalizePhone(value) {
    var digits = value.replace(/[^\d+]/g, '');
    if (/^0\d{9}$/.test(digits)) digits = '+38' + digits;      // 0671234567 → +380671234567
    if (/^380\d{9}$/.test(digits)) digits = '+' + digits;       // 380671234567 → +380671234567
    return digits;
  }

  function validate() {
    var firstInvalid = null;

    if (!directionEl.value) { showError('direction', 'errDirection'); firstInvalid = firstInvalid || directionEl; }
    else clearError('direction');

    if (nameEl.value.trim().length < 2) { showError('name', 'errName'); firstInvalid = firstInvalid || nameEl; }
    else clearError('name');

    var phone = phoneEl.value.trim();
    if (!phone) { showError('phone', 'errPhoneEmpty'); firstInvalid = firstInvalid || phoneEl; }
    else if (!/^\+380\d{9}$/.test(normalizePhone(phone))) { showError('phone', 'errPhone'); firstInvalid = firstInvalid || phoneEl; }
    else clearError('phone');

    if (firstInvalid) firstInvalid.focus();
    return !firstInvalid;
  }

  ['direction', 'name', 'phone'].forEach(function (field) {
    var el = document.getElementById(field);
    el.addEventListener(field === 'direction' ? 'change' : 'input', function () {
      if (shownErrors[field]) clearError(field);
    });
  });

  function resetForm() {
    form.reset();
    ['direction', 'name', 'phone'].forEach(clearError);
    success.hidden = true;
    form.hidden = false;
  }

  form.addEventListener('submit', function (e) {
    e.preventDefault();
    if (!validate()) return;

    var data = {
      direction: directionEl.value,
      directionTitle: directionEl.options[directionEl.selectedIndex].textContent,
      name: nameEl.value.trim(),
      phone: normalizePhone(phoneEl.value),
      lang: currentLang
    };

    var submitBtn = form.querySelector('.btn-submit');
    submitBtn.disabled = true;
    submitBtn.textContent = MSG[currentLang].sending;

    sendRequest(data).then(function () {
      form.hidden = true;
      success.hidden = false;
      success.focus();
    }).finally(function () {
      submitBtn.disabled = false;
      submitBtn.textContent = t('fSubmit');
    });
  });

  /* ЗАГЛУШКА: серверної частини ще немає (див. README, «Відкриті питання»).
     Коли буде визначено, хто й як отримує заявки, замініть на, наприклад:
       return fetch('/api/signup', { method: 'POST',
         headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) });  */
  function sendRequest(data) {
    return new Promise(function (resolve) { window.setTimeout(resolve, 500); });
  }

  document.getElementById('form-again').addEventListener('click', function () {
    resetForm();
    directionEl.focus();
  });

  /* ---------- Запуск ---------- */
  var saved = storageGet('scm-lang');
  if (saved === 'en') setLang('en');
})();
