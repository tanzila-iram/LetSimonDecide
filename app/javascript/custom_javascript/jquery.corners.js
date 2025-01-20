/**
 * jQuery Corners Plugin
 * Updated for automatic global initialization
 * Adds rounded corners to elements with fallback for older browsers.
 */
(function ($) {
  $.fn.corners = function (options = '') {
    const N = 'rounded_by_jQuery_corners'; // Class to prevent duplicate processing
    const config = parseOptions(options);

    // Check for native browser support
    const supportsWebkit = 'WebkitBorderRadius' in document.body.style;
    const supportsMoz = 'MozBorderRadius' in document.body.style;

    return this.each(function () {
      const $element = $(this);
      if ($element.hasClass(N)) return; // Skip already processed elements

      $element.addClass(N);

      const parsedConfig = parseOptionsFromClass(this.className, config);
      const elementName = this.nodeName.toLowerCase();

      if (elementName === 'input') replaceInputWithAnchor(this);

      if (supportsWebkit && parsedConfig.webkit) {
        applyWebkitCorners(this, parsedConfig);
      } else if (supportsMoz && parsedConfig.mozilla) {
        applyMozCorners(this, parsedConfig);
      } else {
        fallbackRenderCorners(this, parsedConfig);
      }
    });

    // Parse options from class or default
    function parseOptions(str = '', defaults = {}) {
      const options = {
        sizex: 5,
        sizey: 5,
        tl: false,
        tr: false,
        bl: false,
        br: false,
        webkit: true,
        mozilla: true,
      };
      Object.assign(options, defaults);

      str.split(' ').forEach((option) => {
        if (option.endsWith('px')) {
          const size = parseInt(option, 10);
          options.sizex = size;
          options.sizey = size;
        } else {
          switch (option) {
            case 'top-left': options.tl = true; break;
            case 'top-right': options.tr = true; break;
            case 'bottom-left': options.bl = true; break;
            case 'bottom-right': options.br = true; break;
            case 'webkit': options.webkit = true; break;
            case 'mozilla': options.mozilla = true; break;
          }
        }
      });
      return options;
    }

    // Apply WebKit-specific corners
    function applyWebkitCorners(element, config) {
      const $el = $(element);
      const radius = `${config.sizex}px ${config.sizey}px`;
      if (config.tl) $el.css('WebkitBorderTopLeftRadius', radius);
      if (config.tr) $el.css('WebkitBorderTopRightRadius', radius);
      if (config.bl) $el.css('WebkitBorderBottomLeftRadius', radius);
      if (config.br) $el.css('WebkitBorderBottomRightRadius', radius);
    }

    // Apply Mozilla-specific corners
    function applyMozCorners(element, config) {
      const $el = $(element);
      const radius = `${config.sizex}px`;
      if (config.tl) $el.css('MozBorderRadiusTopleft', radius);
      if (config.tr) $el.css('MozBorderRadiusTopright', radius);
      if (config.bl) $el.css('MozBorderRadiusBottomleft', radius);
      if (config.br) $el.css('MozBorderRadiusBottomright', radius);
    }

    // Fallback rendering for unsupported browsers
    function fallbackRenderCorners(element, config) {
      const $el = $(element);
      const borderRadiusDiv = $('<div>').css({
        border: `1px solid`,
        padding: config.sizey + 'px',
        margin: config.sizex + 'px',
      });
      $el.wrap(borderRadiusDiv);
    }

    // Replace input elements with anchors for compatibility
    function replaceInputWithAnchor(input) {
      const $input = $(input);
      const $anchor = $('<a>').addClass($input.attr('class')).text($input.val());
      $anchor.on('click', function () {
        const form = $input.closest('form');
        if (form) form.submit();
      });
      $input.replaceWith($anchor);
    }
  };

  // Automatically initialize on page load
  $(document).ready(function () {
    $('[data-corners]').corners(); // Automatically apply corners to elements with `data-corners` attribute
  });
})(jQuery);
