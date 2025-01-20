/**
 * jQuery ClueTip Plugin
 * Updated for automatic global initialization
 * Displays dynamic tooltips with configurable options.
 */
(function ($) {
  $.fn.cluetip = function (options) {
    const defaults = {
      width: 275,
      height: 'auto',
      zIndex: 97,
      positionBy: 'auto', // Auto, fixed, or mouse
      topOffset: 15,
      leftOffset: 15,
      activation: 'hover', // Trigger event: hover, click, focus
      ajaxCache: true,
      ajaxSettings: {
        dataType: 'html',
      },
      showTitle: true,
      closeText: 'Close',
      closePosition: 'top',
      delayedClose: 0,
      fx: { open: 'show', close: '' },
      dropShadow: true,
      dropShadowSteps: 6,
      hoverClass: '',
      tracking: false,
      onShow: function () {}, // Callback after showing the tooltip
      onHide: function () {}, // Callback after hiding the tooltip
    };

    const settings = $.extend(true, {}, defaults, options);

    // Function to handle tooltip display
    const showTooltip = function (event) {
      const $target = $(this);
      const tooltipId = 'cluetip-tooltip';
      let $tooltip = $('#' + tooltipId);

      // Create tooltip if it doesn't exist
      if (!$tooltip.length) {
        $tooltip = $('<div>', { id: tooltipId, class: 'cluetip' })
          .css({
            position: 'absolute',
            zIndex: settings.zIndex,
            width: settings.width,
          })
          .appendTo('body');
      }

      // Fetch content for the tooltip
      const content = $target.attr('title') || $target.data('cluetip') || 'No content available';
      $tooltip.html(content);

      // Adjust tooltip position
      const pageX = event.pageX + settings.leftOffset;
      const pageY = event.pageY + settings.topOffset;
      $tooltip.css({ top: pageY, left: pageX }).fadeIn('fast');

      // Hide the original title attribute to prevent native tooltips
      $target.data('title', $target.attr('title')).removeAttr('title');
    };

    // Function to hide the tooltip
    const hideTooltip = function () {
      const $tooltip = $('#cluetip-tooltip');
      $tooltip.fadeOut('fast', function () {
        $(this).remove();
      });

      // Restore the original title attribute
      $(this).attr('title', $(this).data('title'));
    };

    // Bind the tooltip activation event
    return this.each(function () {
      const $element = $(this);

      if (settings.activation === 'hover') {
        $element.on('mouseenter', showTooltip).on('mouseleave', hideTooltip);
      } else if (settings.activation === 'click') {
        $element.on('click', function (event) {
          event.preventDefault();
          showTooltip.call(this, event);
        });
        $(document).on('click', hideTooltip);
      } else if (settings.activation === 'focus') {
        $element.on('focus', showTooltip).on('blur', hideTooltip);
      }
    });
  };

  // Automatically initialize the plugin globally
  $(document).ready(function () {
    $('[data-cluetip]').cluetip(); // Automatically apply cluetip to elements with `data-cluetip` attribute
  });
})(jQuery);
