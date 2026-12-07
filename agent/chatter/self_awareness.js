'use strict';

const exelynSadar = require('../../core/exelyn_sadar');
const exelynEksplorasi = require('../../core/exelyn_eksplorasi');

function isSelfQuery(input) {
  const q = input.toLowerCase();

  return /(siapa kamu|siapa lu|kamu siapa|lu ai apa|ai apa|tentang lu|diri lu|fitur|bisa apa|memory|crew|agent|EXELYN CLI|exelyn)/i.test(q);
}

function answerSelfQuery(input) {
  const sadar = exelynSadar.answer(input);
  if (sadar) return sadar;
  return null;
}

module.exports = {
  isSelfQuery,
  answerSelfQuery,
};
