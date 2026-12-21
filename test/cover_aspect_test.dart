import 'package:duanju_app/models.dart';
import 'package:duanju_app/ui/app_scope.dart';
import 'package:duanju_app/ui/explore/explore_hero.dart';
import 'package:duanju_app/ui/widgets/cover_image.dart';
import 'package:duanju_app/ui/widgets/drama_grid.dart';
import 'package:duanju_app/ui/widgets/drama_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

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

  testWidgets('landscape phone grid uses two wider columns', (tester) async {
    SourceSite.install([
      SourceSite.fromJson({
        'id': 'tangxin',
        'name': '糖心Vlog',
        'coverAspect': 'landscape',
      }),
    ]);
    final repository = FakeRepository();
    late SliverGridRegularTileLayout landscape;
    late SliverGridRegularTileLayout portrait;
    await tester.pumpWidget(
      AppScope(
        repository: repository,
        formFactor: FormFactor.phone,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              SliverGridRegularTileLayout layout(double aspect) =>
                  AdaptivePosterGridDelegate.drama(
                        context,
                        coverAspect: aspect,
                      ).getLayout(
                        const SliverConstraints(
                          axisDirection: AxisDirection.down,
                          growthDirection: GrowthDirection.forward,
                          userScrollDirection: ScrollDirection.idle,
                          scrollOffset: 0,
                          precedingScrollExtent: 0,
                          overlap: 0,
                          remainingPaintExtent: 600,
                          crossAxisExtent: 358,
                          crossAxisDirection: AxisDirection.right,
                          viewportMainAxisExtent: 600,
                          remainingCacheExtent: 600,
                          cacheOrigin: 0,
                        ),
                      )
                      as SliverGridRegularTileLayout;
              landscape = layout(16 / 9);
              portrait = layout(2 / 3);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    expect(landscape.crossAxisCount, 2);
    expect(portrait.crossAxisCount, 3);
    expect(
      landscape.childCrossAxisExtent,
      greaterThan(portrait.childCrossAxisExtent * 1.45),
    );
  });

  testWidgets('landscape continue-watching hero stacks a large poster on top', (
    tester,
  ) async {
    SourceSite.install([
      SourceSite.fromJson({
        'id': 'tangxin',
        'name': '糖心Vlog',
        'coverAspect': 'landscape',
      }),
    ]);
    final repository = FakeRepository();
    const item = Drama(id: 'tangxin:1', source: 'tangxin', title: '横版海报测试');
    await tester.pumpWidget(
      AppScope(
        repository: repository,
        formFactor: FormFactor.phone,
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 358,
                child: ExploreHero(
                  drama: item,
                  kicker: '继续观看',
                  meta: '看到第 1 集 · 共 1 集',
                  action: '继续第 1 集',
                  onPlay: () {},
                  onDetail: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final cover = tester.getSize(find.byType(DramaCover));
    expect(cover.width, closeTo(330, 0.5));
    expect(cover.height, closeTo(330 * 9 / 16, 0.5));
    expect(
      tester.getTopLeft(find.text('横版海报测试')).dy,
      greaterThan(tester.getBottomLeft(find.byType(DramaCover)).dy),
    );
  });
}
