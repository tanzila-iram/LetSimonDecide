// app/javascript/lsd_functions_fbconnect.js

function initializeFacebookSDK() {
  // Initialize Facebook Connect
  if (typeof FB !== 'undefined') {
      FB.init("64ed5e3d4463935477114f1dd585cd85"); // LSD App
      console.log('FB SDK initialized for LSD App.');
  } else {
      console.log('FB SDK not loaded.');
  }
}

function auth_using_fb() {
  // Get the user's data from FB
  const fb_uid = FB.Facebook.apiClient.get_session().uid;
  FB.Facebook.apiClient.fql_query(
      'SELECT first_name, last_name, name, sex, birthday, birthday_date, locale, profile_url FROM user WHERE uid=' + fb_uid,
      function (results) {
          const lang = results[0].locale.split("_");
          const locale = lang[0] === "es" ? "es-MX" : "en-US";
          const sex = results[0].sex || "";
          let date_fb = ["01", "01", "1900"];

          if (results[0].birthday_date) {
              if (results[0].birthday_date.length === 10) {
                  date_fb = results[0].birthday_date.split("/");
              }
          }

          update_userbox(
              fb_uid,
              results[0].first_name,
              results[0].last_name,
              results[0].name,
              sex,
              results[0].profile_url,
              `${date_fb[2]}-${date_fb[0]}-${date_fb[1]}`,
              locale,
              'FB.Connect.logoutAndRedirect("./");return false;'
          );
      }
  );
}

function update_userbox(fb_uid, first_name, last_name, name, sex, url, birthday, locale, logout) {
  $.get("/fb_session", {
      fb_uid: fb_uid,
      fb_fn: first_name,
      fb_ln: last_name,
      fb_name: name,
      fb_sex: sex,
      fb_birthday: birthday,
      fb_locale: locale
  }, function (data) {
      if (data !== "0") {
          if (data === "-1") {
              window.location = "/lsd_decisions/new";
          } else if (data.startsWith("?")) {
              window.location = "/lsd_decisions/new" + data;
          } else {
              window.location = "/lsd_users/edit/" + data;
          }
      } else {
          alert("unknown error");
      }
  });
}

function link_using_fb() {
  const fb_uid = FB.Facebook.apiClient.get_session().uid;

  $.get("/lsd_sessions/fb_linkaccounts", { fb_uid: fb_uid }, function (data) {
      if (data !== "0") {
          window.location = '/lsd_userprofiles/' + data + '/edit';
      } else {
          alert("unknown error");
      }
  });
}

// Automatically execute on DOMContentLoaded
document.addEventListener("DOMContentLoaded", function () {
  // Run only if the FB SDK is expected to be initialized
  const fbElements = document.querySelectorAll("#login, #login_confirm, #password1, #password_confirm");
  if (fbElements.length > 0) {
      initializeFacebookSDK();
  }
});
