//
//  Demo9ViewController.m
//  HXPhotoPickerExample
//
//  Created by Silence on 2018/2/14.
//  Copyright © 2018年 Silence. All rights reserved.
//

#import "Demo9ViewController.h"
#import "Demo9ViewCell.h"
#import "Demo9Model.h"
#import "HXPhotoPicker.h"
#import "HXPhotoSubViewCell.h"
#define HasMasonry (__has_include(<Masonry/Masonry.h>) || __has_include("Masonry.h"))
@interface Demo9ViewController ()<UITableViewDelegate,UITableViewDataSource, UIContextMenuInteractionDelegate>
@property (strong, nonatomic) UITableView *tableView;
@property (strong, nonatomic) NSMutableArray *dataArray;
@property (strong, nonatomic) UIContextMenuInteraction *previewInteraction;
@end

@implementation Demo9ViewController

- (void)hx_updateColorAppearance {
    [self preferredStatusBarUpdateAnimation];
    [self changeStatus];
}
- (UIStatusBarStyle)preferredStatusBarStyle {
    if (UITraitCollection.currentTraitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self changeStatus];
}

- (void)changeStatus {
    [self setNeedsStatusBarAppearanceUpdate];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    HXRegisterColorAppearanceChanges(self, @selector(hx_updateColorAppearance));
//    self.navigationController.navigationBar.translucent = YES;
// Fallback on earlier versions
    self.view.backgroundColor = [UIColor whiteColor];
    self.view.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return UIColor.blackColor;
        }
        return UIColor.whiteColor;
    }];

#if (!HasSDWebImage && !HasYYKitOrWebImage && !HasMasonry)
    hx_showAlert(self, @"pod导入SDWebImage或YYWebImage，以及Masonry后再查看此demo", nil, @"确定", nil, nil, nil);
    return;
#endif
    
    self.dataArray = [NSMutableArray array];
    for (int i = 0; i < 10; i++) {
        Demo9Model *model = [[Demo9Model alloc] init];
        if (i == 0) {
            NSURL *url = [[NSBundle mainBundle] URLForResource:@"c81" withExtension:@"mp4"];
//            HXCustomAssetModel *assetModel1 = [HXCustomAssetModel assetWithNetworkImageURL:[NSURL URLWithString:@"https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1539156782143&di=dc52a95270831d8bc10e5bf78f6626b4&imgtype=0&src=http%3A%2F%2Fh.hiphotos.baidu.com%2Fzhidao%2Fwh%253D450%252C600%2Fsign%3D038e2a1cacc27d1ea57333c02ee58158%2Fe61190ef76c6a7ef19aa309ef5faaf51f2de66fe.jpg"] selected:YES];
            HXCustomAssetModel *assetModel1 = [HXCustomAssetModel assetWithNetworkImageURL:[NSURL URLWithString:@"https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1539156872167&di=93cd047350dfc7a60fa9e89e30079b25&imgtype=0&src=http%3A%2F%2Fpic.9ht.com%2Fup%2F2018-5%2F15252310743961744.gif"] networkThumbURL:[NSURL URLWithString:@"https://goss.veer.com/creative/vcg/veer/1600water/veer-129342703.jpg"] selected:YES];
            
            HXCustomAssetModel *assetModel2 = [HXCustomAssetModel livePhotoAssetWithNetworkImageURL:[NSURL URLWithString:@"http://oss-cn-hangzhou.aliyuncs.com/tsnrhapp/5ed15ef7-3411-4f5e-839b-10664d796919.jpg"] networkVideoURL:[NSURL URLWithString:@"http://tsnrhapp.oss-cn-hangzhou.aliyuncs.com/chartle/fufeiduanpian.mp4"] selected:YES];
            
            HXCustomAssetModel *assetModel3 = [HXCustomAssetModel assetWithNetworkImageURL:[NSURL URLWithString:@"https://ss1.bdstatic.com/70cFuXSh_Q1YnxGkpoWK1HF6hhy/it/u=3935625616,3616422245&fm=27&gp=0.jpg"] selected:YES];
            HXCustomAssetModel *assetModel4 = [HXCustomAssetModel assetWithNetworkImageURL:[NSURL URLWithString:@"https://user-images.githubusercontent.com/9622345/82725518-0bba0780-9d10-11ea-81fb-c5b29a0f7394.gif"] selected:YES];
            
            NSURL *imageURL = [[NSBundle mainBundle] URLForResource:@"livephoto_image" withExtension:@"jpeg"];
            NSURL *videoURL = [[NSBundle mainBundle] URLForResource:@"c81" withExtension:@"mp4"];
            HXCustomAssetModel *assetModel5 = [HXCustomAssetModel livePhotoAssetWithLocalImagePath:imageURL localVideoURL:videoURL selected:YES];
//            HXCustomAssetModel *assetModel5 = [HXCustomAssetModel assetWithNetworkImageURL:[NSURL URLWithString:@"https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1539156872167&di=93cd047350dfc7a60fa9e89e30079b25&imgtype=0&src=http%3A%2F%2Fpic.9ht.com%2Fup%2F2018-5%2F15252310743961744.gif"] selected:YES];
            HXCustomAssetModel *assetModel6 = [HXCustomAssetModel assetWithLocalVideoURL:url selected:YES];
            
            model.customAssetModels = @[assetModel1, assetModel2, assetModel3, assetModel4, assetModel5, assetModel6];
        }
        [self.dataArray addObject:model];
    }
    // Do any additional setup after loading the view.
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, hxNavigationBarHeight, self.view.hx_w, self.view.hx_h - hxNavigationBarHeight) style:UITableViewStyleGrouped];
    self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.tableView.alwaysBounceVertical = YES;
    self.tableView.estimatedRowHeight = 0;
    self.tableView.estimatedSectionHeaderHeight = 0;
    self.tableView.estimatedSectionFooterHeight = 0;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    [self.tableView registerClass:[Demo9ViewCell class] forCellReuseIdentifier:@"CellId"];
    [self.view addSubview:self.tableView];
    
    self.previewInteraction = [[UIContextMenuInteraction alloc] initWithDelegate:self];
    [self.tableView addInteraction:self.previewInteraction];
}
#pragma mark - < UITableViewDataSource >
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArray.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    Demo9ViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"CellId"];
    Demo9Model *model = self.dataArray[indexPath.section];
    model.section = indexPath.section;
    cell.model = model;
    HXWeakSelf
    [cell setPhotoViewChangeHeightBlock:^(UITableViewCell *mycell) {
        NSIndexPath *myIndexPath = [weakSelf.tableView indexPathForCell:mycell];
        if (myIndexPath) {
            [weakSelf.tableView reloadRowsAtIndexPaths:@[myIndexPath] withRowAnimation:0];
        }
    }];
    return cell;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    Demo9Model *model = self.dataArray[indexPath.section];
    return model.cellHeight;
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 10;
}
    
- (UIContextMenuConfiguration *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configurationForMenuAtLocation:(CGPoint)location {
    NSIndexPath *indexPath = [self.tableView indexPathForRowAtPoint:location];
    if (!indexPath) {
        return nil;
    }
    Demo9ViewCell *cell = (Demo9ViewCell *)[self.tableView cellForRowAtIndexPath:indexPath];
    HXPhotoSubViewCell *view = [cell.photoView previewingContextViewWithPoint:[self.tableView convertPoint:location toView:cell]];
    if (!view) {
        return nil;
    }
    HXPhotoModel *model = view.model;
    HXPhoto3DTouchViewController *previewController = [[HXPhoto3DTouchViewController alloc] init];
    previewController.model = model;
    previewController.indexPath = indexPath;
    previewController.image = view.imageView.image;
    previewController.preferredContentSize = model.previewViewSize;
    HXWeakSelf
    previewController.downloadImageComplete = ^(HXPhoto3DTouchViewController *vc, HXPhotoModel *downloadedModel) {
        if (!downloadedModel.loadOriginalImage) {
            Demo9ViewCell *myCell = (Demo9ViewCell *)[weakSelf.tableView cellForRowAtIndexPath:vc.indexPath];
            NSIndexPath *myIndexPath = [myCell.photoView currentModelIndexPath:downloadedModel];
            HXPhotoSubViewCell *subCell = (HXPhotoSubViewCell *)[myCell.photoView.collectionView cellForItemAtIndexPath:myIndexPath];
            [subCell resetNetworkImage];
        }
    };
    previewController.contextMenuProvider = ^UIMenu *{
        UIAction *likeAction = [UIAction actionWithTitle:@"赞" image:nil identifier:nil handler:^(__kindof UIAction *action) {
            [weakSelf.view hx_showImageHUDText:@"点赞成功!"];
        }];
        UIAction *commentAction = [UIAction actionWithTitle:@"评论" image:nil identifier:nil handler:^(__kindof UIAction *action) {
            [weakSelf.view hx_showImageHUDText:@"评论成功!"];
        }];
        UIAction *favoriteAction = [UIAction actionWithTitle:@"收藏" image:nil identifier:nil handler:^(__kindof UIAction *action) {
            [weakSelf.view hx_showImageHUDText:@"收藏成功!"];
        }];
        return [UIMenu menuWithTitle:@"" children:@[likeAction, commentAction, favoriteAction]];
    };
    return [UIContextMenuConfiguration configurationWithIdentifier:indexPath previewProvider:^UIViewController *{
        return previewController;
    } actionProvider:^UIMenu *(NSArray<UIMenuElement *> *suggestedActions) {
        return previewController.contextMenuProvider ? previewController.contextMenuProvider() : nil;
    }];
}
- (UITargetedPreview *)hx_contextMenuPreviewForIdentifier:(id)identifier {
    if (![identifier isKindOfClass:[NSIndexPath class]]) {
        return nil;
    }
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:(NSIndexPath *)identifier];
    if (!cell) {
        return nil;
    }
    return [[UITargetedPreview alloc] initWithView:cell];
}
- (UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configuration:(UIContextMenuConfiguration *)configuration highlightPreviewForItemWithIdentifier:(id<NSCopying>)identifier {
    return [self hx_contextMenuPreviewForIdentifier:(id)identifier];
}
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
- (UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction previewForHighlightingMenuWithConfiguration:(UIContextMenuConfiguration *)configuration {
    return [self hx_contextMenuPreviewForIdentifier:(id)configuration.identifier];
}
#pragma clang diagnostic pop
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willPerformPreviewActionForMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(id<UIContextMenuInteractionCommitAnimating>)animator {
    HXPhoto3DTouchViewController *previewController = (HXPhoto3DTouchViewController *)animator.previewViewController;
    [animator addCompletion:^{
        Demo9ViewCell *cell = (Demo9ViewCell *)[self.tableView cellForRowAtIndexPath:previewController.indexPath];
        [cell.photoView jumpPreviewViewControllerWithModel:previewController.model];
    }];
}
    
- (void)dealloc {
    if (self.previewInteraction) {
        [self.tableView removeInteraction:self.previewInteraction];
    }
    NSSLog(@"dealloc");
}
@end
