//
//  HXCustomCollectionReusableView.m
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/11/8.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import "HXCustomCollectionReusableView.h"

@implementation HXCustomLayer

- (CGFloat)zPosition {
    return 0;
}

@end

@implementation HXCustomCollectionReusableView
+ (Class)layerClass {
    return [HXCustomLayer class];
}
@end
