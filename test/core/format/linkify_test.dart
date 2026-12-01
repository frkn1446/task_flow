import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/format/linkify.dart';

void main() {
  test('plain text stays one part', () {
    expect(linkify('merhaba dünya'), [(text: 'merhaba dünya', isLink: false)]);
    expect(linkify(''), isEmpty);
  });

  test('finds http, https and www addresses', () {
    expect(linkify('bak https://a.b/c ve www.x.org ve http://d.e'), [
      (text: 'bak ', isLink: false),
      (text: 'https://a.b/c', isLink: true),
      (text: ' ve ', isLink: false),
      (text: 'www.x.org', isLink: true),
      (text: ' ve ', isLink: false),
      (text: 'http://d.e', isLink: true),
    ]);
  });

  test('sentence punctuation stays outside the link', () {
    expect(linkify('git: https://a.b/c.'), [
      (text: 'git: ', isLink: false),
      (text: 'https://a.b/c', isLink: true),
      (text: '.', isLink: false),
    ]);
    expect(linkify('(bkz https://a.b), olur'), [
      (text: '(bkz ', isLink: false),
      (text: 'https://a.b', isLink: true),
      (text: '), olur', isLink: false),
    ]);
  });

  test('a bracket the address opened stays inside', () {
    expect(linkify('https://tr.wikipedia.org/wiki/Foo_(bar)'), [
      (text: 'https://tr.wikipedia.org/wiki/Foo_(bar)', isLink: true),
    ]);
  });

  test('link targets get a scheme when missing', () {
    expect(linkTarget('www.x.org'), 'https://www.x.org');
    expect(linkTarget('WWW.x.org'), 'https://WWW.x.org');
    expect(linkTarget('http://d.e'), 'http://d.e');
  });
}
