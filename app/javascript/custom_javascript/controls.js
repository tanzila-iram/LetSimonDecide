class AutocompleterBase {
  constructor(element, update, options = {}) {
    this.element = document.querySelector(element);
    this.update = document.querySelector(update);
    this.hasFocus = false;
    this.changed = false;
    this.active = false;
    this.index = 0;
    this.entryCount = 0;
    this.oldElementValue = this.element.value;

    this.options = Object.assign({
      paramName: this.element.name,
      tokens: [],
      frequency: 0.4,
      minChars: 1,
      autoSelect: false,
      onShow: (element, update) => {
        update.style.display = 'block';
        update.style.position = 'absolute';
        update.style.opacity = 1;
        update.style.transition = 'opacity 0.15s ease-in-out';
      },
      onHide: (element, update) => {
        update.style.opacity = 0;
        setTimeout(() => (update.style.display = 'none'), 150);
      },
    }, options);

    this.element.setAttribute('autocomplete', 'off');
    this.update.style.display = 'none';

    this.element.addEventListener('blur', this.onBlur.bind(this));
    this.element.addEventListener('keydown', this.onKeyPress.bind(this));
  }

  show() {
    this.options.onShow(this.element, this.update);
  }

  hide() {
    this.options.onHide(this.element, this.update);
  }

  onBlur() {
    setTimeout(() => this.hide(), 250);
    this.hasFocus = false;
    this.active = false;
  }

  onKeyPress(event) {
    if (this.active) {
      switch (event.key) {
        case 'Tab':
        case 'Enter':
          this.selectEntry();
          event.preventDefault();
          break;
        case 'Escape':
          this.hide();
          this.active = false;
          break;
        case 'ArrowUp':
          this.markPrevious();
          this.render();
          event.preventDefault();
          break;
        case 'ArrowDown':
          this.markNext();
          this.render();
          event.preventDefault();
          break;
        default:
          break;
      }
    } else if (event.key !== 'Tab' && event.key !== 'Enter') {
      this.changed = true;
      this.hasFocus = true;
      clearTimeout(this.observer);
      this.observer = setTimeout(this.onObserverEvent.bind(this), this.options.frequency * 1000);
    }
  }

  markPrevious() {
    if (this.index > 0) {
      this.index--;
    } else {
      this.index = this.entryCount - 1;
    }
    this.getEntry(this.index).scrollIntoView({ block: 'nearest' });
  }

  markNext() {
    if (this.index < this.entryCount - 1) {
      this.index++;
    } else {
      this.index = 0;
    }
    this.getEntry(this.index).scrollIntoView({ block: 'nearest' });
  }

  render() {
    if (this.entryCount > 0) {
      Array.from(this.update.children).forEach((child, i) => {
        if (i === this.index) {
          child.classList.add('selected');
        } else {
          child.classList.remove('selected');
        }
      });
      if (this.hasFocus) {
        this.show();
        this.active = true;
      }
    } else {
      this.active = false;
      this.hide();
    }
  }

  selectEntry() {
    this.active = false;
    this.updateElement(this.getCurrentEntry());
  }

  updateElement(selectedElement) {
    if (this.options.updateElement) {
      this.options.updateElement(selectedElement);
    } else {
      const value = selectedElement.textContent.trim();
      const bounds = this.getTokenBounds();
      if (bounds[0] !== -1) {
        const newValue = this.element.value.substring(0, bounds[0]);
        this.element.value = newValue + value + this.element.value.substring(bounds[1]);
      } else {
        this.element.value = value;
      }
    }
    this.oldElementValue = this.element.value;
    this.element.focus();
    if (this.options.afterUpdateElement) {
      this.options.afterUpdateElement(this.element, selectedElement);
    }
  }

  getCurrentEntry() {
    return this.getEntry(this.index);
  }

  getEntry(index) {
    return this.update.children[index];
  }

  getTokenBounds() {
    const value = this.element.value;
    const diff = this.getFirstDifferencePos(value, this.oldElementValue);
    const tokens = this.options.tokens || [];
    let prevTokenPos = -1, nextTokenPos = value.length;

    tokens.forEach((token) => {
      const prevPos = value.lastIndexOf(token, diff - 1);
      if (prevPos > prevTokenPos) prevTokenPos = prevPos;

      const nextPos = value.indexOf(token, diff);
      if (nextPos !== -1 && nextPos < nextTokenPos) nextTokenPos = nextPos;
    });

    return [prevTokenPos + 1, nextTokenPos];
  }

  getFirstDifferencePos(newS, oldS) {
    const boundary = Math.min(newS.length, oldS.length);
    for (let i = 0; i < boundary; i++) {
      if (newS[i] !== oldS[i]) return i;
    }
    return boundary;
  }

  onObserverEvent() {
    this.changed = false;
    if (this.getToken().length >= this.options.minChars) {
      this.getUpdatedChoices();
    } else {
      this.active = false;
      this.hide();
    }
    this.oldElementValue = this.element.value;
  }

  getToken() {
    const bounds = this.getTokenBounds();
    return this.element.value.substring(bounds[0], bounds[1]).trim();
  }

  getUpdatedChoices() {
    // To be implemented in derived classes (e.g., AJAX or local data fetch)
    console.warn('getUpdatedChoices should be implemented in derived classes.');
  }
}

class AjaxAutocompleter extends AutocompleterBase {
  constructor(element, update, url, options = {}) {
    super(element, update, options);
    this.url = url;
  }

  getUpdatedChoices() {
    const query = `${encodeURIComponent(this.options.paramName)}=${encodeURIComponent(this.getToken())}`;
    const params = this.options.parameters ? `${query}&${this.options.parameters}` : query;

    fetch(`${this.url}?${params}`)
      .then((response) => response.text())
      .then((data) => {
        this.updateChoices(data);
      })
      .catch((error) => {
        console.error('Error fetching autocomplete data:', error);
      });
  }

  updateChoices(choices) {
    this.update.innerHTML = choices;
    this.entryCount = this.update.children.length;
    this.index = 0;
    this.render();
  }
}
