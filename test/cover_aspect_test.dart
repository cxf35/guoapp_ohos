import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duanju_app/models.dart';
import 'package:duanju_app/ui/widgets/drama_grid.dart';
import 'package:duanju_app/ui/widgets/drama_tile.dart';

void main() {
  test('source modules can declare landscape covers', () {
    final site = SourceSite.fromJson({
      'id': 'tangxin',
      'name': '糖心Vlog',
      'available': true,
      'coverAspect': 'landscape',
    });
    expect(site.landscapeCover, isTrue);
    expect(site.coverRatio, closeTo(16 / 9, 1e-9));

    final portrait = SourceSite.fromJson({'id': 'hongguo', 'name': '红果'});
    expect(portrait.landscapeCover, isFalse);
    expect(portrait.coverRatio, closeTo(2 / 3, 1e-9));

    SourceSite.install([site, portrait]);
    const landscape = Drama(id: 'tangxin:1', source: 'tangxin', title: '横版');
    const normal = Drama(id: 'hongguo:1', source: 'hongguo', title: '竖版');
    expect(landscape.landscapeCover, isTrue);
    expect(landscape.coverAspectRatio, closeTo(16 / 9, 1e-9));
    expect(normal.landscapeCover, isFalse);
  });

  test('landscape tiles are shorter and mixed grids use the taller ratio', () {
    final portraitExtent = DramaTile.extentForMetrics(
      100,
      textScaler: TextScaler.noScaling,
      television: false,
      coverAspect: 2 / 3,
    );
    final landscapeExtent = DramaTile.extentForMetrics(
      100,
      textScaler: TextScaler.noScaling,
      television: false,
      coverAspect: 16 / 9,
    );
    expect(landscapeExtent, lessThan(portraitExtent));

    SourceSite.install([
      SourceSite.fromJson({
        'id': 'tangxin',
        'name': '糖心Vlog',
        'coverAspect': 'landscape',
      }),
      SourceSite.fromJson({'id': 'hongguo', 'name': '红果'}),
    ]);
    const landscape = Drama(id: 'tangxin:1', source: 'tangxin', title: '横版');
    const normal = Drama(id: 'hongguo:1', source: 'hongguo', title: '竖版');
    expect(sharedCoverAspect([landscape]), closeTo(16 / 9, 1e-9));
    expect(sharedCoverAspect([landscape, normal]), closeTo(2 / 3, 1e-9));
    expect(sharedCoverAspect(const []), closeTo(2 / 3, 1e-9));
  });
}
