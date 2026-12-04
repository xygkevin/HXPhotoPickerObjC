//
//  UIImage+HXExtension.m
//  HXPhotoPickerExample
//
//  Created by Silence on 17/2/15.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import "UIImage+HXExtension.h"
#import "HXPhotoTools.h"
#import <ImageIO/ImageIO.h>
#import <Accelerate/Accelerate.h>

@implementation UIImage (HXExtension)
+ (UIImage *)hx_imageNamed:(NSString *)imageName {
    if (!imageName) {
        return nil;
    }
    UIImage *image;
    NSBundle *bundle = [NSBundle hx_photoPickerBundle];
    if (bundle) {
        NSString *path = [bundle pathForResource:@"images" ofType:nil];
        path = [path stringByAppendingPathComponent:imageName];
        image = [UIImage imageNamed:path];
    }
    if (!image) {
        image = [self imageNamed:imageName];
    }
    return image;
}
+ (UIImage *)hx_imageContentsOfFile:(NSString *)imageName {
    if (!imageName) {
        return nil;
    }
    UIImage *image;
    NSBundle *bundle = [NSBundle hx_photoPickerBundle];
    if (bundle) {
        NSString *path = [bundle pathForResource:@"images" ofType:nil];
        path = [path stringByAppendingPathComponent:imageName];
        image = [UIImage imageWithContentsOfFile:path];
    }
    if (!image) {
        image = [self imageNamed:imageName];
    }
    return image;
}
+ (UIImage *)hx_thumbnailImageForVideo:(NSURL *)videoURL atTime:(NSTimeInterval)time {
    AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:videoURL options:nil];
    if (!asset) {
        return nil;
    }
    AVAssetImageGenerator *assetImageGenerator =[[AVAssetImageGenerator alloc] initWithAsset:asset];
    assetImageGenerator.appliesPreferredTrackTransform = YES;
    assetImageGenerator.apertureMode = AVAssetImageGeneratorApertureModeEncodedPixels;
    CGImageRef thumbnailImageRef = NULL;
    CFTimeInterval thumbnailImageTime = time;
    NSError *thumbnailImageGenerationError = nil;
    thumbnailImageRef = [assetImageGenerator copyCGImageAtTime:CMTimeMake(thumbnailImageTime, 60)actualTime:NULL error:&thumbnailImageGenerationError];
    UIImage*thumbnailImage = thumbnailImageRef ? [[UIImage alloc]initWithCGImage: thumbnailImageRef] : nil;
    CGImageRelease(thumbnailImageRef);
    return thumbnailImage;
}
+ (UIImage *)hx_animatedGIFWithImageSourceRef:(CGImageSourceRef)source {
    //获取gif文件的帧数
    size_t count = CGImageSourceGetCount(source);
    UIImage *animatedImage;
    if (count > 1) { //大于一张图片时
        NSMutableArray *images = [NSMutableArray array];
        //设置gif播放的时间
        NSTimeInterval duration = 0.0f; 
        for (size_t i = 0; i < count; i++) {
            //获取gif指定帧的像素位图
            CGImageRef image = CGImageSourceCreateImageAtIndex(source, i, NULL);
            if (!image) {
                continue;
            }
            //获取每张图的播放时间
            duration += [self frameDurationAtIndex:i source:source];
            [images addObject:[UIImage imageWithCGImage:image scale:HXScreenScale() orientation:UIImageOrientationUp]];
            CGImageRelease(image);
        }
        if (!duration) {//如果播放时间为空
            duration = (1.0f / 10.0f) * count;
        }
        animatedImage = [UIImage animatedImageWithImages:images duration:duration];
    }
    
    return animatedImage;
}
+ (UIImage *)hx_animatedGIFWithURL:(NSURL *)URL {
    if (!URL) {
        return nil;
    }
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)URL, NULL);
    
    UIImage *animatedImage = [self hx_animatedGIFWithImageSourceRef:source];
    if (!animatedImage) {
        animatedImage = [UIImage imageWithContentsOfFile:URL.relativePath];
    }
    CFRelease(source);
    return animatedImage;
}
+ (UIImage *)hx_animatedGIFWithData:(NSData *)data {
    if (!data) {
        return nil;
    }
    //通过CFData读取gif文件的数据
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
    
    UIImage *animatedImage = [self hx_animatedGIFWithImageSourceRef:source];
    if (!animatedImage) {
        animatedImage = [UIImage imageWithData:data];
    }
    
    CFRelease(source);
    return animatedImage;
}

+ (float)frameDurationAtIndex:(NSUInteger)index source:(CGImageSourceRef)source {
    float frameDuration = 0.1f;
    //获取这一帧图片的属性字典
    CFDictionaryRef cfFrameProperties = CGImageSourceCopyPropertiesAtIndex(source, index, nil);
    NSDictionary *frameProperties = (__bridge NSDictionary *)cfFrameProperties;
    //获取gif属性字典
    NSDictionary *gifProperties = frameProperties[(NSString *)kCGImagePropertyGIFDictionary];
    //获取这一帧持续的时间
    NSNumber *delayTimeUnclampedProp = gifProperties[(NSString *)kCGImagePropertyGIFUnclampedDelayTime];
    if (delayTimeUnclampedProp) {
        frameDuration = [delayTimeUnclampedProp floatValue];
    }
    else {
        NSNumber *delayTimeProp = gifProperties[(NSString *)kCGImagePropertyGIFDelayTime];
        if (delayTimeProp) {
            frameDuration = [delayTimeProp floatValue];
        }
    }
    //如果帧数小于0.1,则指定为0.1
    if (frameDuration < 0.011f) {
        frameDuration = 0.100f;
    }
    CFRelease(cfFrameProperties);
    return frameDuration;
}

- (UIImage *)hx_normalizedImage {
    if (self.imageOrientation == UIImageOrientationUp) return self;
    CGSize size = self.size;
    return HXGraphicsImage(size, self.scale, NO, ^(CGContextRef context) {
        [self drawInRect:(CGRect){CGPointZero, size}];
    });
}

- (UIImage *)hx_scaleImagetoScale:(float)scaleSize {
    CGSize size = CGSizeMake(self.size.width * scaleSize, self.size.height * scaleSize);
    return HXGraphicsImage(size, 1, NO, ^(CGContextRef context) {
        [self drawInRect:CGRectMake(0, 0, size.width, size.height)];
    });
}

- (UIImage *)hx_rotationImage:(UIImageOrientation)orient {
    CGRect bnds = CGRectZero;
    UIImage* copy = nil;
    CGImageRef imag = self.CGImage;
    CGRect rect = CGRectZero;
    CGAffineTransform tran = CGAffineTransformIdentity;
    
    rect.size.width = CGImageGetWidth(imag) * self.scale;
    rect.size.height = CGImageGetHeight(imag) * self.scale;
    
    while (rect.size.width * rect.size.height > 3 * 1000 * 1000) {
        rect.size.width /= 2;
        rect.size.height /= 2;
    }
    
    bnds = rect;
    
    switch (orient)
    {
        case UIImageOrientationUp:
            return self;
            
        case UIImageOrientationUpMirrored:
            tran = CGAffineTransformMakeTranslation(rect.size.width, 0.0);
            tran = CGAffineTransformScale(tran, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown:
            tran = CGAffineTransformMakeTranslation(rect.size.width,
                                                    rect.size.height);
            tran = CGAffineTransformRotate(tran, M_PI);
            break;
            
        case UIImageOrientationDownMirrored:
            tran = CGAffineTransformMakeTranslation(0.0, rect.size.height);
            tran = CGAffineTransformScale(tran, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeft:
            bnds = swapWidthAndHeight(bnds);
            tran = CGAffineTransformMakeTranslation(0.0, rect.size.width);
            tran = CGAffineTransformRotate(tran, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeftMirrored:
            bnds = swapWidthAndHeight(bnds);
            tran = CGAffineTransformMakeTranslation(rect.size.height,
                                                    rect.size.width);
            tran = CGAffineTransformScale(tran, -1.0, 1.0);
            tran = CGAffineTransformRotate(tran, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRight:
            bnds = swapWidthAndHeight(bnds);
            tran = CGAffineTransformMakeTranslation(rect.size.height, 0.0);
            tran = CGAffineTransformRotate(tran, M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored:
            bnds = swapWidthAndHeight(bnds);
            tran = CGAffineTransformMakeScale(-1.0, 1.0);
            tran = CGAffineTransformRotate(tran, M_PI / 2.0);
            break;
            
        default:
            return self;
    }
    
    copy = HXGraphicsImage(bnds.size, 1, NO, ^(CGContextRef ctxt) {
        switch (orient) {
            case UIImageOrientationLeft:
            case UIImageOrientationLeftMirrored:
            case UIImageOrientationRight:
            case UIImageOrientationRightMirrored:
                CGContextScaleCTM(ctxt, -1.0, 1.0);
                CGContextTranslateCTM(ctxt, -rect.size.height, 0.0);
                break;
            default:
                CGContextScaleCTM(ctxt, 1.0, -1.0);
                CGContextTranslateCTM(ctxt, 0.0, -rect.size.height);
                break;
        }
        CGContextConcatCTM(ctxt, tran);
        CGContextDrawImage(ctxt, rect, imag);
    });
    return copy;
}
/** 交换宽和高 */
static CGRect swapWidthAndHeight(CGRect rect) {
    CGFloat swap = rect.size.width;
    
    rect.size.width = rect.size.height;
    rect.size.height = swap;
    
    return rect;
}

+ (UIImage *)hx_imageWithColor:(UIColor *)color havingSize:(CGSize)size {
    return HXGraphicsImage(size, 1, NO, ^(CGContextRef context) {
        CGContextSetFillColorWithColor(context, color.CGColor);
        CGContextFillRect(context, CGRectMake(0, 0, size.width, size.height));
    });
}
- (UIImage *)hx_cropInRect:(CGRect)rect {
    if (CGPointEqualToPoint(CGPointZero, rect.origin) && CGSizeEqualToSize(self.size, rect.size)) {
        return self;
    }
    UIImage *smallImage = nil;
    CGImageRef sourceImageRef = [self CGImage];
    CGImageRef newImageRef = CGImageCreateWithImageInRect(sourceImageRef, rect);
    if (newImageRef) {
        smallImage = [UIImage imageWithCGImage:newImageRef scale:self.scale orientation:self.imageOrientation];
        CGImageRelease(newImageRef);
    }

    return smallImage;
}
- (UIImage *)hx_roundClipingImage {
    CGSize size = self.size;
    return HXGraphicsImage(size, 1, NO, ^(CGContextRef context) {
        UIBezierPath *path = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(0, 0, size.width, size.height)];
        [path addClip];
        [self drawAtPoint:CGPointZero];
    });
}
- (UIImage *)hx_scaleToFillSize:(CGSize)size {
    if (CGSizeEqualToSize(self.size, size)) {
        return self;
    }
    
    return HXGraphicsImage(size, self.scale, NO, ^(CGContextRef context) {
        [self drawInRect:CGRectMake(0, 0, size.width, size.height)];
    });
}
/** 合并图片（图片大小一致） */
- (UIImage *)hx_mergeimages:(NSArray <UIImage *>*)images {
    CGSize size = self.size;
    while (size.width * size.height > 3 * 1000 * 1000) {
        size.width /= 2;
        size.height /= 2;
    }
    return HXGraphicsImage(size, 0, NO, ^(CGContextRef context) {
        [self drawInRect:CGRectMake(0, 0, size.width, size.height)];
        for (UIImage *image in images) {
            CGSize imageSize = image.size;
            while (imageSize.width * imageSize.height > 3 * 1000 * 1000) {
                imageSize.width /= 2;
                imageSize.height /= 2;
            }
            [image drawInRect:CGRectMake(0, 0, imageSize.width, imageSize.height)];
        }
    });
}
/** 合并图片(图片大小以第一张为准) */
+ (UIImage *)hx_mergeimages:(NSArray <UIImage *>*)images {
    UIImage *firstImage = images.firstObject;
    return HXGraphicsImage(firstImage.size, 0, NO, ^(CGContextRef context) {
        for (UIImage *image in images) {
            [image drawInRect:CGRectMake(0, 0, image.size.width, image.size.height)];
        }
    });
}
+ (CGSize)hx_scaleImageSizeBySize:(CGSize)imageSize targetSize:(CGSize)size isBoth:(BOOL)isBoth {
    
    /** 原图片大小为0 不再往后处理 */
    if (CGSizeEqualToSize(imageSize, CGSizeZero)) {
        return imageSize;
    }
    
    CGFloat width = imageSize.width;
    CGFloat height = imageSize.height;
    CGFloat targetWidth = size.width;
    CGFloat targetHeight = size.height;
    CGFloat scaleFactor = 0.0;
    CGFloat scaledWidth = targetWidth;
    CGFloat scaledHeight = targetHeight;
    CGPoint thumbnailPoint = CGPointMake(0.0, 0.0);
    if(CGSizeEqualToSize(imageSize, size) == NO){
        CGFloat widthFactor = targetWidth / width;
        CGFloat heightFactor = targetHeight / height;
        if (isBoth) {
            if(widthFactor > heightFactor){
                scaleFactor = widthFactor;
            }
            else{
                scaleFactor = heightFactor;
            }
        } else {
            if(widthFactor > heightFactor){
                scaleFactor = heightFactor;
            }
            else{
                scaleFactor = widthFactor;
            }
        }
        scaledWidth = width * scaleFactor;
        scaledHeight = height * scaleFactor;
        if(widthFactor > heightFactor){
            thumbnailPoint.y = (targetHeight - scaledHeight) * 0.5;
        }else if(widthFactor < heightFactor){
            thumbnailPoint.x = (targetWidth - scaledWidth) * 0.5;
        }
    }
    return CGSizeMake(ceilf(scaledWidth), ceilf(scaledHeight));
}
- (UIImage*)hx_scaleToFitSize:(CGSize)size {
    if (CGSizeEqualToSize(self.size, size)) {
        return self;
    }
    CGFloat width = CGImageGetWidth(self.CGImage);
    CGFloat height = CGImageGetHeight(self.CGImage);
    
    float verticalRadio = size.height*1.0/height;
    float horizontalRadio = size.width*1.0/width;
    
    float radio = 1;
    if(verticalRadio>1 && horizontalRadio>1)
    {
        radio = verticalRadio > horizontalRadio ? horizontalRadio : verticalRadio;
    }
    else
    {
        radio = verticalRadio < horizontalRadio ? verticalRadio : horizontalRadio;
    }
    
    width = roundf(width*radio);
    height = roundf(height*radio);
    
    int xPos = (size.width - width)/2;
    int yPos = (size.height-height)/2;
    
    return HXGraphicsImage(size, self.scale, NO, ^(CGContextRef context) {
        [self drawInRect:CGRectMake(xPos, yPos, width, height)];
    });
}
@end
